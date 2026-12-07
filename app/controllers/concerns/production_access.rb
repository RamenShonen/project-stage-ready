module ProductionAccess
  extend ActiveSupport::Concern

  included do
    before_action :set_organization
  end

  private

  def set_organization
    @membership = current_user.memberships.find_by!(organization_id: params.expect(:organization_id))
    @organization = @membership.organization
  end

  def set_production
    @production = visible_productions.find(params.expect(:production_id))
  end

  def require_manager
    head :forbidden unless @membership.production_manager?
  end

  def use_hong_kong_time(&action)
    Time.use_zone("Hong Kong", &action)
  end

  def visible_productions
    productions = @organization.productions
    return productions if @membership.production_manager?

    productions.where(id: @membership.production_assignments.select(:production_id))
  end
end
