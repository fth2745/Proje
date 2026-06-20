output "website_url" {
  description = "Projenin yayinlandigi Load Balancer adresi"
  value       = "http://${module.compute.alb_dns_name}"
}
