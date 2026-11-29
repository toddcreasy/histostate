# The training image registry. Each image is tagged with the git commit it was built from; the
# shared module makes tags immutable, scans on push, and keeps the 10 newest images.

module "ecr" {
  source = "git::https://github.com/toddcreasy/project-template.git//modules/ecr-repo?ref=modules-v1.0.0"

  name = local.name
}

moved {
  from = aws_ecr_repository.training
  to   = module.ecr.aws_ecr_repository.this
}

moved {
  from = aws_ecr_lifecycle_policy.training
  to   = module.ecr.aws_ecr_lifecycle_policy.this
}
