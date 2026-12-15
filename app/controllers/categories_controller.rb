class CategoriesController < ApplicationController
  before_action :authenticate_user!
    before_action :authorize_admin!

  before_action :set_category, only: [:show, :edit, :update, :destroy]

  def index
    @categories = Category.all
  end

  def show
  end

  def edit 
  end

  def new
    @category = Category.new
  end


  def create
    @category = Category.new(category_params)

    if @category.save
      redirect_to categories_path, notice: "Category created succesfully"
    else
      render :new , status: :unprocessable_entity
    end
  end

  def update 
    if @category.update(category_params)
      redirect_to categories_path, notice: "Category updated successfully"
    else
      render :edit , status: :unprocessable_entity
    end


  end

  def destroy
    if @category.destroy
      redirect_to categories_path, notice: "Category deleted successfully"
    else
      redirect_to categories_path, alert: @category.errors.full_messages.to_sentence
    end

  end

  private 

  def category_params
    params.require(:category).permit(:name)
  end

  def set_category
    @category = Category.find(params[:id])
  end

  def authorize_admin!
    unless current_user&.admin?
      redirect_to categories_path , alert: "You are not authorized to access category"
    end
  end



end
