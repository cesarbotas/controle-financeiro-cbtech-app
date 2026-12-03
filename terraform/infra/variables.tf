variable "github_token" {
  description = "Token de acesso do GitHub (PAT) usado para gerenciar rulesets. Fornecido via TF_VAR_github_token no Actions."
  type        = string
  sensitive   = true
}

variable "owner" {
  description = "Organização ou usuário dono do repositório."
  type        = string
  default     = "cesarbotas"
}

variable "repository" {
  description = "Nome do repositório."
  type        = string
  default     = "controle-financeiro-cbtech-app"
}

variable "required_approvals" {
  description = "Número de aprovações exigidas no PR para a branch main."
  type        = number
  default     = 1
}

variable "required_status_checks" {
  description = "Checks de status obrigatórios antes do merge na main."
  type        = list(string)
  default = [
    "Terraform Plan",
  ]
}
