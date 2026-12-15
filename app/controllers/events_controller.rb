class EventsController < ApplicationController
  before_action :authenticate_user!, except: [:show]
  before_action :set_event, only: [:show, :edit, :update, :destroy,:publish]
  before_action :authorize_event_owner, only: [ :edit, :update, :destroy,:publish]

  def index
    unless user_signed_in?
      redirect_to root_path
      return 
    end
    
    @events = current_user.events
  end

  def show
  end

  def edit 
  end

  def new
    @event = Event.new
  end

  def create
    @event = Event.new(event_params)
    @event.user = current_user

    if @event.save
      redirect_to events_path, notice: "event created succesfully"
    else
      render :new , status: :unprocessable_entity
    end
  end

  def update 
    if @event.update(event_params)
      redirect_to events_path, notice: "event updated successfully"
    else
      render :edit , status: :unprocessable_entity
    end

  end

  def publish
    if @event.update(status: :published)
      redirect_to events_path, notice: "Event published successfully."
    else
      redirect_to events_path, alert: @event.errors.full_messages.to_sentence
    end
  end

  def destroy
    if @event.destroy
      redirect_to events_path, notice: "event deleted successfully"
    else
      redirect_to events_path, alert: @event.errors.full_messages.to_sentence
    end

  end

  private 

  def event_params
    params.require(:event).permit(:title,
                                                      :description,
                                                      :venue,
                                                      :city,
                                                      :start_time,
                                                      :end_time,
                                                      :category_id
                                                      )
  end

  def set_event
    @event = Event.find(params[:id])
  end
  
  def authorize_event_owner
    return unless user_signed_in?

    unless @event.user_id == current_user.id
      redirect_to events_path, alert: "You are not authorized to access this event."
      return 
    end
  end

end
