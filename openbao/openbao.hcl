ui = true

storage "raft" {
  path    = "/openbao/data"
  node_id = "openbao"
}

listener "tcp" {
  address         = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_disable     = 1
}

api_addr     = "http://openbao:8200"
cluster_addr = "http://openbao:8201"

audit "file" "file" {
  description = "File audit device"
  options {
    file_path = "/openbao/audit/audit.log"
  }
}
