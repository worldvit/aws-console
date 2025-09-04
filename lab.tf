locals {
  availability_zones = ["ap-northeast-2a", "ap-northeast-2c", "ap-northeast-2b"]
  raw_tag_name       = "WebServer / API-Tier / v1.2"
  port_list_string   = " 80, 443, 8080 "
  duplicate_names    = ["app", "db", "cache", "app"]

# ===================================================
# count, for_each
# ===================================================
  user_list_for_count = ["alice", "bob", "charlie"]
  user_set_for_each   = toset(["alice", "bob", "charlie"])

 # ===================================================
 # Dynamic
 # ===================================================

  web_ingress_ports = [80, 443, 8080]

  server_specs = {
    "dev"  = "t3.small"
    "prod" = "t3.large"
  }

  # ===================================================
  # numeric data
  # ===================================================
  numeric_data = {
    numbers = [-12.5, 4, 99]
    base    = 2
    power   = 10
  }

  # ===================================================
  # String Functions
  # ===================================================
  string_data = {
    multiline       = "Hello Terraform\nThis is a new line.\n"
    format          = "Welcome, %s! You are in the %s region."
    name            = "Alice"
    raw_tag_name    = "WebServer / API-Tier / v1.2" # 카테고리로 이동
    port_list_string = " 80, 443, 8080 "            # 카테고리로 이동
    string_to_split = "us-west-2a|us-west-2b|us-west-2c"
  }

  # ===================================================
  # Collection Functions
  # ===================================================
  collection_data = {
    # 기존 상단에 있던 변수들
    availability_zones = ["ap-northeast-2a", "ap-northeast-2c", "ap-northeast-2b"]
    duplicate_names    = ["app", "db", "cache", "app"]

    # 중복된 두 블록을 하나로 병합
    bools           = [true, true, false]
    map_for_lookup  = { "dev" = "t3.small", "prod" = "t3.large" }
    map1            = { a = 1, b = 2 }
    map2            = { b = 99, c = 3 }
    list1           = ["x", "y"]
    list2           = ["z"]
    nested_list     = [[10, 20], [30]]
    list_to_slice   = ["zero", "one", "two", "three", "four"]
    zip_keys        = ["name", "region", "owner"]
    zip_values      = ["bastion-host", "us-west-2", "admin"]
    list_for_search = ["nginx", "apache", "caddy"]
  }

  # ===================================================
  # Encoding Functions
  # ===================================================
  object_for_encoding = {
    # 중복된 두 블록의 내용을 하나로 병합
    id      = 777
    user_id = 12345
    service = "billing-api"
    tags    = ["prod", "critical"]
    scopes  = ["read", "write"]
    enabled = true
  }

  # ===================================================
  # Filesystem Functions
  # ===================================================
  template_vars = {
    hostname = "app-server-01"
    env      = "production"
    port     = 8080
  }

  # ===================================================
  # Date & Time, Hash & Crypto, IP Network Functions
  # ===================================================
  network_cidr = "192.168.0.0/24"

  # ===================================================
  # Type Conversion & Conditional Functions
  # ===================================================
  type_conversion_data = {
    bool_string = "true"
    num_string  = "42"
  }

  validation_data = {
    optional_map    = { required_key = "This value exists." }
    coalesce_values = [null, "", "first-valid-string"]
    coalesce_lists  = [[], [1, 2], [3, 4]]
    one_values      = [null, "the-only-one", null]
  }

  # ===================================================
  # users 맵 (별도 유지)
  # ===================================================
  users = {
    "dev_user" = {
      id          = 101
      email       = "dev@example.com"
      permissions = {
        can_read  = true
        can_write = false
      }
    }
    "ops_user" = {
      id          = 202
      email       = "ops@example.com"
      permissions = {
        can_read  = true
        can_write = true
      }
    }
  }
}

# 방법 1: `count`를 사용하여 IAM 사용자 생성
resource "aws_iam_user" "users_with_count" {
  count = length(local.user_list_for_count)
  name  = "count-user-${local.user_list_for_count[count.index]}"
  tags  = { ManagedBy = "count" }
}

# 방법 2: `for_each`를 사용하여 IAM 사용자 생성
resource "aws_iam_user" "users_with_for_each" {
  for_each = local.user_set_for_each
  name     = "foreach-user-${each.key}"
  tags     = { ManagedBy = "for_each" }
}

resource "aws_security_group" "dynamic_sg_example" {
  name = "dynamic-sg"
  # web_ingress_ports 리스트를 순회하며 ingress 블록을 3개 생성합니다.
  dynamic "ingress" {
    for_each = toset(local.web_ingress_ports)

    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  tags = { Name = "Dynamic-SG" }
}
