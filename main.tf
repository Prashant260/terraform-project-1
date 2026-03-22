resource "aws_vpc" "main_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "devops-vpc"
}
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.main_vpc.id
  cidr_block              = "10.0.0.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "devops_public_subnet"
 }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main_vpc.id
  
  tags = {
    Name = "devops_IGW"
 }
}

resource "aws_route_table" "public_route_table" {
  vpc_id  = aws_vpc.main_vpc.id
  
  route {
    cidr_block  = "0.0.0.0/0"
    gateway_id  = aws_internet_gateway.igw.id
}  
  tags = {
    Name = "Devops_Route_Table"
 
}
}

resource "aws_route_table_association" "public_subnet_association"{
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_instance" "webserver" {
  ami  = "ami-0f58b397bc5c1f2e8"
  instance_type = "t3.micro"

  subnet_id = aws_subnet.public_subnet.id
 
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  
  tags = {
    Name = "terraform-ec2"
}
}

resource "aws_security_group" "web_sg" {
  name        = "terraform_web_sg"
  description = "allow SSH and HTTP"
  vpc_id      = aws_vpc.main_vpc.id
  
  ingress {
   description = "allow ssh"
   from_port   = 22
   to_port     = 22
   protocol    = "tcp"
   cidr_blocks = ["0.0.0.0/0"]

}

  ingress {
    description = "allow http"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
}

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
}
}

resource "aws_s3_bucket" "terraform_state" {
  bucket = "terraform-state-prashant-2026"
  
  tags {
    Name = "terraform_state_bucket"
}
}

resource "aws_dynamodb_table" "terraform_lock" {
  name         = "terraform-lock-table"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"
  
  attribute {
    name = "LockID"
    type = "s"
}
}

