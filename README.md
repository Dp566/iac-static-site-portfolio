# Cloud Portfolio Static Site with Terraform, S3, and CloudFront

This project demonstrates how to host a modern, stylish static portfolio website on AWS S3, distribute it globally using CloudFront CDN, and manage all infrastructure as code with Terraform.

## Features

- **Static Portfolio Website**: Responsive, modern HTML/CSS/JS site showcasing projects and skills.
- **AWS S3**: Stores and serves static website files.
- **AWS CloudFront**: Global CDN for fast, secure content delivery.
- **Terraform**: Infrastructure as Code for repeatable, version-controlled deployments.
- **Best Practices**: Clean code, `.gitignore`, and no secrets in version control.

## Folder Structure

```
IAC_using_CDN/
│
├── site/           # Static website files (index.html, style.css, etc.)
├── terraform/      # Terraform configuration files
├── .gitignore
└── README.md
```

## How to Use

1. **Clone the repository**
    ```sh
    git clone https://github.com/yourusername/your-repo.git
    cd IAC_using_CDN/terraform
    ```

2. **Configure AWS credentials**
    - Run `aws configure` or set environment variables for your AWS account.

3. **Initialize and apply Terraform**
    ```sh
    terraform init
    terraform apply
    ```
    - This will provision the S3 bucket, upload your static site, and create the CloudFront distribution.

4. **Access your site**
    - Use the CloudFront domain name from the AWS Console or Terraform output.

## Custom Domain & HTTPS (Optional)

- Request an ACM certificate in AWS for your domain.
- Update the CloudFront distribution and Route 53 DNS as needed (see comments in `main.tf`).

## Notes

- **Do not commit AWS credentials or secrets.**
- The `terraform.lock.hcl` file ensures consistent provider versions.
- For updates to your site, change files in `site/` and re-run `terraform apply`.

## License

MIT License

---

**Contact:**  
Deep Pokala  
[theepkumar95@gmail.com](mailto:theepkumar95@gmail.com)