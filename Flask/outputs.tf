output "flask_server_public_ip" {
  description = "The public IP address of the Flask web server."
  value       = aws_instance.flask_server.public_ip
}

output "web_app_url" {
  description = "The URL to access the deployed Flask application."
  value       = "http://${aws_instance.flask_server.public_ip}"
}
