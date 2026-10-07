# Same per-process protection as the existing development MemoryStore, including
# when general caching is disabled. Multi-process hosting needs a shared store.
Rails.application.config.x.authentication_rate_limit_store = ActiveSupport::Cache::MemoryStore.new
# Keep recovery unavailable until an actual email delivery service is configured.
Rails.application.config.x.password_reset_enabled = false
