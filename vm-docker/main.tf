resource "terraform_data" "docker" {
  triggers_replace = filesha256("${path.module}/cloud-init.yaml")

  provisioner "local-exec" {
    command = "multipass launch 24.04 --name docker-lab --cpus 2 --memory 2G --disk 15G --cloud-init cloud-init.yaml"
  }

  provisioner "local-exec" {
    when    = destroy
    command = "multipass delete --purge docker-lab"
  }
}