# One bucket for Nextflow: work/ is its scratch space (expires after 30 days) and results/ holds
# checkpoints, logs, and trace files. Private and TLS only (the shared private-bucket module). Not
# versioned: results are written once per run and the final model is also a GitHub release asset.

data "aws_caller_identity" "current" {}

module "bucket" {
  source = "git::https://github.com/toddcreasy/project-template.git//modules/private-bucket?ref=modules-v1.0.0"

  name = "${local.name}-batch-${data.aws_caller_identity.current.account_id}"
}

moved {
  from = aws_s3_bucket.batch
  to   = module.bucket.aws_s3_bucket.this
}

moved {
  from = aws_s3_bucket_public_access_block.batch
  to   = module.bucket.aws_s3_bucket_public_access_block.this
}

moved {
  from = aws_s3_bucket_ownership_controls.batch
  to   = module.bucket.aws_s3_bucket_ownership_controls.this
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.batch
  to   = module.bucket.aws_s3_bucket_server_side_encryption_configuration.this
}

moved {
  from = aws_s3_bucket_policy.batch
  to   = module.bucket.aws_s3_bucket_policy.this
}

resource "aws_s3_bucket_lifecycle_configuration" "batch" {
  bucket = module.bucket.id
  rule {
    id     = "expire-work"
    status = "Enabled"
    filter {
      prefix = "work/"
    }
    expiration {
      days = 30
    }
  }
  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"
    filter {}
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
