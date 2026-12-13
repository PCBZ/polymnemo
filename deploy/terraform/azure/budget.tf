# Monthly cost budget on the resource group (#175). It saves nothing by itself:
# it exists so a cost jump shows up as an email within days, not on the invoice
# a month later — the Nov 2026 bill was the first sign crawlers kept prod awake.
# Scoped to the whole resource group, so it also covers the test app, which
# attaches to the same group.
#
# Notifications go to the group's Owners (inherited from the subscription),
# so no address is committed here; contact_emails adds more if needed.

# Pinned at first apply. A monthly budget may only start in the current month,
# so a hard-coded date would break a first apply in a later month; time_static
# keeps the value stable in state after that.
resource "time_static" "budget_start" {}

resource "azurerm_consumption_budget_resource_group" "monthly" {
  name              = "${var.service_name}-monthly"
  resource_group_id = module.container_apps.resource_group_id
  amount            = var.budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = formatdate("YYYY-MM-01'T'00:00:00Z", time_static.budget_start.rfc3339)
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 80
    threshold_type = "Actual"
    contact_roles  = ["Owner"]
    contact_emails = var.budget_contact_emails
  }

  notification {
    enabled        = true
    operator       = "GreaterThanOrEqualTo"
    threshold      = 100
    threshold_type = "Forecasted"
    contact_roles  = ["Owner"]
    contact_emails = var.budget_contact_emails
  }
}
