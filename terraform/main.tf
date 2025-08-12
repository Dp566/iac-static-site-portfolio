provider "aws" {
  region = "us-east-1"
}

# 1. S3 Bucket for static website
resource "aws_s3_bucket" "site" {
  bucket = "my-static-site-bucket-cdn-20250812" # Change to a unique name

  website {
    index_document = "index.html"
    error_document = "index.html"
  }

  force_destroy = true
}

# 2. Public Read Policy for S3 Bucket
resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.site.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = "*"
      Action = ["s3:GetObject"]
      Resource = "${aws_s3_bucket.site.arn}/*"
    }]
  })
}

# 3. Upload static files to S3
resource "aws_s3_bucket_object" "site_files" {
  for_each = fileset("${path.module}/../site", "**/*.*")
  bucket   = aws_s3_bucket.site.id
  key      = each.value
  source   = "${path.module}/../site/${each.value}"
  content_type = lookup({
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    png  = "image/png"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    svg  = "image/svg+xml"
  }, split(".", each.value)[length(split(".", each.value)) - 1], "application/octet-stream")
  etag    = filemd5("${path.module}/../site/${each.value}")
}

# 4. CloudFront Distribution
resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  default_root_object = "index.html"

  origin {
    domain_name = aws_s3_bucket.site.website_endpoint
    origin_id   = "s3-site-origin"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-site-origin"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  price_class = "PriceClass_100"

  viewer_certificate {
    cloudfront_default_certificate = true
    # Uncomment and configure below for custom domain and SSL
    # acm_certificate_arn = aws_acm_certificate.cert.arn
    # ssl_support_method  = "sni-only"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }
}

# (Optional) ACM Certificate for Custom Domain
# resource "aws_acm_certificate" "cert" {
#   domain_name       = "yourdomain.com"
#   validation_method = "DNS"
# }

# (Optional) Route53 Record for Custom Domain
# resource "aws_route53_record" "cdn_alias" {
#   zone_id = "YOUR_ZONE_ID"
#   name    = "yourdomain.com"
#   type    = "A"
#   alias {
#     name                   = aws_cloudfront_distribution.cdn.domain_name
#     zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
#     evaluate_target_health = false
#   }
# }