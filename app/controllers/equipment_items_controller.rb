class EquipmentItemsController < ApplicationController
  include ProductionAccess

  before_action :require_manager
  before_action :set_item, only: %i[edit update]

  def index
    @item = @organization.equipment_items.build
    load_inventory
  end

  def create
    @item = @organization.equipment_items.build(item_params)
    if @item.save
      redirect_to organization_equipment_items_path(@organization), status: :see_other, notice: "Equipment added."
    else
      load_inventory
      render :index, status: 422
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to organization_equipment_items_path(@organization), status: :see_other, notice: "Equipment updated."
    else
      render :edit, status: 422
    end
  end

  private

  def set_item
    @item = @organization.equipment_items.find(params.expect(:id))
  end

  def load_inventory
    @condition = params[:condition].to_s.presence_in(EquipmentItem.conditions.keys)
    @items = @organization.equipment_items.order(:name)
    @items = @items.where(condition: @condition) if @condition
  end

  def item_params
    params.expect(equipment_item: %i[name condition])
  end
end
