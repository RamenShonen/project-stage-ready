class OrganizationsController < ApplicationController
  def index
    @organizations = current_user.organizations.order(:name)
  end
end
