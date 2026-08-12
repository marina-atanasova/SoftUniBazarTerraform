terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.0.1"
    }

  }

}

provider "azurerm" {
  features {
  }
}


resource "azurerm_resource_group" "arg" {
  name     = "bazar-app-1"
  location = "Switzerland North"
}

resource "azurerm_service_plan" "asd" {
  name                = "bazar-service-plan"
  resource_group_name = azurerm_resource_group.arg.name
  location            = azurerm_resource_group.arg.location
  os_type             = "Linux"
  sku_name            = "F1"
}

resource "azurerm_linux_web_app" "alwa" {
  name                = "webapp-bazar-app-123456"
  resource_group_name = azurerm_resource_group.arg.name
  location            = azurerm_service_plan.asd.location
  service_plan_id     = azurerm_service_plan.asd.id

  site_config {
    application_stack {
      dotnet_version = "6.0"

    }

    always_on = false
  }
  connection_string {
    name  = "DefaultConnection"
    type  = "SQLAzure"
    value = "Data Source=tcp:${azurerm_mssql_server.msserver.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.msdb.name};User ID=${azurerm_mssql_server.msserver.administrator_login};Password=${azurerm_mssql_server.msserver.administrator_login_password};Trusted_Connection=False; MultipleActiveResultSets=True;"
  }
}

resource "azurerm_mssql_server" "msserver" {
  name                         = "bazarsoftuniserver123456"
  resource_group_name          = azurerm_resource_group.arg.name
  location                     = azurerm_resource_group.arg.location
  version                      = "12.0"
  administrator_login          = "4dm1n157r470r"
  administrator_login_password = "4-v3ry-53cr37-p455w0rd"
}

resource "azurerm_mssql_database" "msdb" {
  name                 = "softunibazar-db"
  server_id            = azurerm_mssql_server.msserver.id
  collation            = "SQL_Latin1_General_CP1_CI_AS"
  license_type         = "LicenseIncluded"
  max_size_gb          = 2
  sku_name             = "S0"
  enclave_type         = "VBS"
  zone_redundant       = false
  storage_account_type = "Local"

  tags = {
    foo = "bar"
  }

  # prevent the possibility of accidental data loss
  lifecycle {
    prevent_destroy = false
  }
}

resource "azurerm_app_service_source_control" "assc" {
  app_id                 = azurerm_linux_web_app.alwa.id
  repo_url               = "test"
  branch                 = "test"
  use_manual_integration = true
}
