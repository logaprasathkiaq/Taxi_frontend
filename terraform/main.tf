terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "awss3bucket" "website" {
  bucket = var.bucket_name

  tags = {
    Name        = "React-Website"
    Environment = "Dev"
  }
}

resource "awss3bucketpublicaccess_block" "website" {
  bucket = awss3bucket.website.id

  blockpublicacls       = false
  blockpublicpolicy     = false
  ignorepublicacls      = false
  restrictpublicbuckets = false
}

resource "awss3bucketwebsiteconfiguration" "website" {
  bucket = awss3bucket.website.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

resource "awss3bucket_policy" "website" {
  bucket = awss3bucket.website.id
  depends_on = [
    awss3bucketpublicaccess_block.website
  ]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${awss3bucket.website.arn}/*"
    }]
  })
}
