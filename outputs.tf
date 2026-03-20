###############################################################################
# Outputs
###############################################################################

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.fleetlane.id
}

output "public_ip" {
  description = "Public IP of the deployed instance"
  value       = aws_instance.fleetlane.public_ip
}

output "public_dns" {
  description = "Public DNS name of the deployed instance"
  value       = aws_instance.fleetlane.public_dns
}

output "app_url" {
  description = "URL to access the FleetLane Lite API"
  value       = "http://${aws_instance.fleetlane.public_ip}"
}

output "grafana_url" {
  description = "URL to access the Grafana dashboard"
  value       = "http://${aws_instance.fleetlane.public_ip}:3000"
}

output "prometheus_url" {
  description = "URL to access the Prometheus UI"
  value       = "http://${aws_instance.fleetlane.public_ip}:9090"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ~/.ssh/fleetlane ubuntu@${aws_instance.fleetlane.public_ip}"
}

output "security_group_id" {
  description = "Security group ID attached to the instance"
  value       = aws_security_group.fleetlane.id
}

output "ami_id" {
  description = "AMI ID used for the instance"
  value       = data.aws_ami.ubuntu.id
}
