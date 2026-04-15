
locals {
  environment = get_env("TG_ENV", "staging")
  accounts = {
    staging    = "963640736459"
    production = "963640736459"
    uat        = "147997159257"
  }

  eks = {
    staging = {
      eks_cluster_arn = "arn:aws:eks:us-east-1:147997159257:cluster/tf-staging-scr"
      eks_oidc_issuer = "oidc.eks.us-east-1.amazonaws.com/id/STAGING_EXAMPLE"
    }

    uat = {
      eks_cluster_arn = "arn:aws:eks:us-east-1:559749677322:cluster/tf-uat-scr"
      eks_oidc_issuer = "oidc.eks.us-east-1.amazonaws.com/id/UAT_EXAMPLE"
    }

    production = {
      eks_cluster_arn = "arn:aws:eks:us-east-1:559749677311:cluster/tf-production-scr"
      eks_oidc_issuer = "oidc.eks.us-east-1.amazonaws.com/id/PROD_EXAMPLE"
    }
  }
}