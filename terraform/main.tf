terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = ">= 5.80"
        }
    }
}

provider "aws" {
    region = "ap-south-1"
}

data "aws_ami" "ubuntu" {
    most_recent = true
    owners = ["099720109477"]

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

#-----------------------------------------------------
##### ~~~~~~ SECURITY GROUP CREATION ~~~~~~  ########
#-----------------------------------------------------

resource "aws_security_group" "sg_snake" {
    name = "Project-SG-Snake"
    description = "Allw SSH and Snake Game NodePort"

    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }    

    ingress {
        from_port = 30082
        to_port = 30082
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    } 

    ingress {
        from_port   = 30300
        to_port     = 30300
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    } 
}

#-----------------------------------------------------
##### ~~~~~~ INSTANCE CREATION ~~~~~~ ########
#-----------------------------------------------------

resource "aws_instance" "snake_server" {
    ami                    = data.aws_ami.ubuntu.id 
    instance_type          = "t3.small" 
    key_name               = "rani"
    vpc_security_group_ids = [aws_security_group.sg_snake.id]

    root_block_device {
        volume_size = 20
        volume_type = "gp3"
    }


    #-----------------------------
    ## ~~~ Bootstrap Data ~~~ ###
    #-----------------------------

    user_data = <<-EOF
                #!/bin/bash
                set -e
                apt-get update -y
                apt-get install -y curl
                curl -sfL https://k3s.io | INSTALL_K3S_EXEC="--write-kubeconfig-mode 644" sh -
                mkdir -p /home/ubuntu/.kube
                cp /etc/rancher/k3s/k3s.yaml /home/ubuntu/.kube/config
                chown -R ubuntu:ubuntu /home/ubuntu/.kube 
                EOF

    tags = {
        Name = "Snake-GitHubActions-K3s"
    }
}


#-----------------------------------------------------------
## ~~~ SERVER DETAILS EXPOSE AFTER INSTANCE CREATION ~~~ ###
#-----------------------------------------------------------

output "ec2_public_ip" {
    value = aws_instance.snake_server.public_ip
}

output "snake_game_url" {
    value = "http://${aws_instance.snake_server.public_ip}:30082"
}


