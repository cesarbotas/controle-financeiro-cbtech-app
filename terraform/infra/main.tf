locals {
  repo = "${var.owner}/${var.repository}"
}

# -----------------------------------------------------------------------------
# Ruleset da branch main: exige PR com aprovação, checks de status e
# histórico linear; proíbe force push e non-fast-forward.
# -----------------------------------------------------------------------------
resource "github_repository_ruleset" "main_branch" {
  repository  = var.repository
  name        = "main-branch-protection"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
      exclude = []
    }
  }

  rules {
    # Exige pull request com aprovações para entrar na main
    pull_request {
      required_approving_review_count   = var.required_approvals
      require_code_owner_review         = false
      dismiss_stale_reviews_on_push     = true
      require_last_push_approval        = true
      required_review_thread_resolution = true
    }

    # Exige que os workflows passem antes do merge
    required_status_checks {
      strict_required_status_checks_policy = true

      required_check {
        context = "Terraform Plan"
      }
    }

    # Histórico linear, sem merge commits
    required_linear_history = true

    # Proíbe non-fast-forward na main
    non_fast_forward = true
  }
}

# -----------------------------------------------------------------------------
# Ruleset de tags de release (v*): tags não podem ser apagadas.
# -----------------------------------------------------------------------------
resource "github_repository_ruleset" "release_tags" {
  repository  = var.repository
  name        = "release-tags-protection"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/tags/v*"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true
  }
}
