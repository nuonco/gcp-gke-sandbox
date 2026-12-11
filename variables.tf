# -----------------------------------------------------------
# Nuon-provided variables (from install stack / app config)
# -----------------------------------------------------------

variable "nuon_id" {
  description = "Nuon install identifier."
  type        = string
}

variable "region" {
  description = "GCP region for the GKE cluster."
  type        = string
}

variable "gcp_credentials_base64" {
  description = "GCP service account credentials JSON, base64 encoded."
  type        = string
  sensitive   = true
  default     = ""
}

variable "project_id" {
  description = "GCP project ID."
  type        = string
}

variable "gke_node_pool_sa_email" {
  description = "Email of the GKE node pool service account (created by install stack)."
  type        = string
}

# -----------------------------------------------------------
# Cluster configuration
# -----------------------------------------------------------

variable "cluster_name" {
  description = "Name for the GKE cluster. Defaults to n-{nuon_id}."
  type        = string
  default     = ""
}

variable "node_machine_type" {
  description = "Machine type for the default node pool."
  type        = string
  default     = "e2-standard-4"
}

variable "node_min_count" {
  description = "Minimum node count per zone for autoscaling."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum node count per zone for autoscaling."
  type        = number
  default     = 10
}

variable "maintenance_recurring_window" {
  description = "Recurring window during which GKE may perform cluster/node maintenance. Null leaves maintenance unrestricted."
  type = object({
    start_time = string
    end_time   = string
    recurrence = string
  })
  default = null
}

variable "node_secure_boot" {
  description = "Enable secure boot on node pool nodes. Only disable if workloads load unsigned kernel modules."
  type        = bool
  default     = true
}

variable "release_channel" {
  description = "GKE release channel. One of: RAPID, REGULAR, STABLE."
  type        = string
  default     = "REGULAR"
}

variable "deletion_protection" {
  description = "Whether to enable deletion protection on the cluster."
  type        = bool
  default     = false
}

variable "cluster_endpoint_public_access" {
  description = "Whether the GKE cluster API endpoint is publicly accessible."
  type        = bool
  default     = true
}

# -----------------------------------------------------------
# Networking (optional — empty = create new VPC)
# -----------------------------------------------------------

variable "network" {
  description = "Existing VPC network name or self_link. If empty, a new VPC is created."
  type        = string
  default     = ""
}

variable "subnetwork" {
  description = "Existing subnetwork name or self_link for GKE. If empty, a new subnet is created."
  type        = string
  default     = ""
}

variable "subnet_cidr" {
  description = "Primary CIDR for the GKE subnet (when creating a new VPC)."
  type        = string
  default     = "10.0.0.0/20"
}

variable "pods_cidr_range" {
  description = "Secondary CIDR range for pods."
  type        = string
  default     = "10.1.0.0/16"
}

variable "services_cidr_range" {
  description = "Secondary CIDR range for services."
  type        = string
  default     = "10.2.0.0/20"
}

# -----------------------------------------------------------
# DNS
# -----------------------------------------------------------

variable "enable_nuon_dns" {
  description = "Whether the cluster should use Nuon-provided DNS."
  type        = string
  default     = "false"
}

variable "public_root_domain" {
  description = "The public root domain."
  type        = string
  default     = ""
}

variable "internal_root_domain" {
  description = "The internal root domain."
  type        = string
  default     = ""
}

# -----------------------------------------------------------
# Linkerd
# -----------------------------------------------------------

variable "enable_linkerd" {
  description = "Whether to install Linkerd service mesh and cert-manager."
  type        = bool
  default     = true
}

# -----------------------------------------------------------
# Namespaces
# -----------------------------------------------------------

variable "additional_namespaces" {
  description = "Extra namespaces to create. The nuon_id namespace is always created."
  type        = list(string)
  default     = []
}

# -----------------------------------------------------------
# Access control
# -----------------------------------------------------------

variable "master_authorized_networks" {
  description = "CIDR blocks authorized to access the GKE control plane."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

# -----------------------------------------------------------
# Labels / tags
# -----------------------------------------------------------

variable "labels" {
  description = "Labels to apply to all resources."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags provided by Nuon for resource identification."
  type        = map(any)
  default     = {}
}

variable "maintenance_sa_email" {
  type        = string
  default     = ""
  description = "Maintenance service account email. When set, a 'maintenance' ClusterRole (admin minus secret reads and namespace deletes by default) is bound to it; pair with roles/container.clusterViewer instead of container.admin."
}

variable "maintenance_cluster_role_rules_override" {
  type        = list(any)
  default     = []
  description = "Replaces the default maintenance ClusterRole rules entirely when non-empty."
}

# -----------------------------------------------------------
# Karpenter
# -----------------------------------------------------------

variable "enable_karpenter" {
  description = "Install Karpenter (karpenter-provider-gcp) with a default GCENodeClass and NodePool. The main node pool keeps running the controller."
  type        = bool
  default     = false
}

variable "karpenter_version" {
  description = "karpenter-provider-gcp chart version."
  type        = string
  default     = "0.7.0"
}

variable "karpenter_replica_count" {
  description = "Karpenter controller replicas."
  type        = number
  default     = 2
}

variable "karpenter_default_nodeclass_spec" {
  description = "If set, replaces the spec of the default GCENodeClass."
  type        = any
  default     = null
}

variable "karpenter_default_nodepool_spec" {
  description = "If set, replaces the spec of the default NodePool."
  type        = any
  default     = null
}

variable "karpenter_extra_helm_values" {
  description = "Extra values for the karpenter helm chart."
  type        = any
  default     = null
}

variable "additional_rbac_roles" {
  type = map(object({
    users  = optional(list(string), [])
    groups = optional(list(string), [])
    namespaced_rules = optional(map(list(object({
      apiGroups     = list(string)
      resources     = list(string)
      verbs         = list(string)
      resourceNames = optional(list(string))
    }))), {})
    cluster_rules = optional(list(object({
      apiGroups     = list(string)
      resources     = list(string)
      verbs         = list(string)
      resourceNames = optional(list(string))
    })), [])
  }))
  default     = {}
  description = "Extra RBAC roles keyed by name. Each gets a Role per namespace in namespaced_rules and a ClusterRole if cluster_rules is set, all bound to users and groups. Empty users or groups are skipped."
}
