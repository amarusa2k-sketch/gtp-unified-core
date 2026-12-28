# AWS Terraform deployment plan — us-east-2

Implement in reviewed increments:
1. Account baseline: MFA, least-privilege IAM, billing alarms, CloudTrail and security contacts.
2. VPC: two AZs, public ingress subnets, private application subnets, isolated database subnets, security groups and VPC endpoints where cost-effective.
3. Edge: Route 53, ACM certificates, CloudFront and WAF (only where the selected app topology needs them).
4. Runtime: ECR, ECS Fargate service, task roles, ALB, autoscaling limits and deployment health checks.
5. Data: encrypted RDS PostgreSQL, private connectivity, automated backups and restore tests; S3 with block-public-access and lifecycle rules.
6. Secrets and keys: Secrets Manager and KMS with narrow IAM policies and rotation plans.
7. Observability: CloudWatch metrics/logs/alarms and CloudTrail retention.

Do not apply Terraform until account ownership, budget alarms, IAM boundaries, region, resource naming and estimated monthly costs are reviewed. No production state or credentials belong in Git.
