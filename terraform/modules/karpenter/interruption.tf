resource "aws_sqs_queue" "interruption" {
  name                      = "${var.cluster_name}-karpenter"
  message_retention_seconds = 300
  sqs_managed_sse_enabled   = true
}

locals {
  interruption_events = {
    scheduled-change = {
      source = "aws.health"
      type   = "AWS Health Event"
    }
    spot-interruption = {
      source = "aws.ec2"
      type   = "EC2 Spot Instance Interruption Warning"
    }
    rebalance = {
      source = "aws.ec2"
      type   = "EC2 Instance Rebalance Recommendation"
    }
    instance-state-change = {
      source = "aws.ec2"
      type   = "EC2 Instance State-change Notification"
    }
    capacity-reservation = {
      source = "aws.ec2"
      type   = "EC2 Capacity Reservation Instance Interruption Warning"
    }
  }
}

resource "aws_cloudwatch_event_rule" "interruption" {
  for_each = local.interruption_events

  name = "${var.cluster_name}-${each.key}"

  event_pattern = jsonencode({
    source        = [each.value.source]
    "detail-type" = [each.value.type]
  })
}

resource "aws_sqs_queue_policy" "interruption" {
  queue_url = aws_sqs_queue.interruption.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEventBridge"
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action   = "sqs:SendMessage"
        Resource = aws_sqs_queue.interruption.arn
        Condition = {
          ArnEquals = {
            "aws:SourceArn" = [
              for rule in aws_cloudwatch_event_rule.interruption :
              rule.arn
            ]
          }
        }
      },
      {
        Sid       = "DenyHTTP"
        Effect    = "Deny"
        Principal = "*"
        Action    = "sqs:*"
        Resource  = aws_sqs_queue.interruption.arn
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}

resource "aws_cloudwatch_event_target" "interruption" {
  for_each = aws_cloudwatch_event_rule.interruption

  rule      = each.value.name
  target_id = "KarpenterInterruptionQueue"
  arn       = aws_sqs_queue.interruption.arn

  depends_on = [aws_sqs_queue_policy.interruption]
}
