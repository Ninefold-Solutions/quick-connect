class BatchesController < BaseController
  before_action :set_batch, only: %i[show edit update destroy update_bucket]

  def index
    authorize :batch
    @bucket_names = Batch.bucket_names_for(current_user.account)
    @visible_buckets = Batch.buckets.except('archive').keys
    @batches = Batch.where.not(bucket: :archive).includes(:contacts).order(:name).to_a
    @batches_by_bucket = @batches.group_by(&:bucket)

    @first = @batches_by_bucket['bucket_1'] || []
    @second = @batches_by_bucket['bucket_2'] || []
    @third = @batches_by_bucket['bucket_3'] || []
    @fourth = @batches_by_bucket['bucket_4'] || []
    @fifth = @batches_by_bucket['bucket_5'] || []
    @sixth = @batches_by_bucket['bucket_6'] || []
  end

  def show
    authorize :batch
    @batch = Batch.find(params[:id])
    @bucket_names = Batch.bucket_names_for(current_user.account)
    @group_labels = GroupLabel.all.order(:name)
    @batch_group_labels = @batch.group_labels

    @contacts = @batch.contacts.order(first_name: :asc)
    contact_events = Event.where(eventable_type: Contact.polymorphic_name, eventable_id: @contacts.select(:id))
    batch_events = Event.where(eventable: @batch)
    @events = contact_events.or(batch_events).order(created_at: :desc)
  end

  def new
    authorize :batch
    @batch = Batch.new(bucket: Batch.buckets.except('archive').keys.first)
  end

  def edit
    authorize @batch
  end

  def create
    authorize :batch
    @batch = Batch.new(batch_params)
    respond_to do |format|
      if @batch.save
        Event.create(user: current_user, action: 'group', action_for_context: 'created a group named',
                     trackable: @batch)
        format.turbo_stream { redirect_to batches_path(batch_id: @batch.id), notice: 'Group was created successfully.' }
        format.html { redirect_to batches_path(batch_id: @batch.id), notice: 'Group was created successfully.' }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(Batch.new, partial: 'batches/form', locals: { batch: @batch })
        end
        format.html { render :new, status: :unprocessable_entity }
      end
    end
  end

  def update
    authorize @batch
    respond_to do |format|
      if @batch.update(batch_params)
        Event.where(trackable: @batch).touch_all
        format.turbo_stream { redirect_to batch_path(@batch), notice: 'Group was updated successfully.' }
        format.html { redirect_to batch_path(@batch), notice: 'Group was updated successfully.' }
      else
        format.turbo_stream { redirect_to edit_batch_path(@batch), alert: 'Group was not updated successfully.' }
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  def contacts
    authorize :batch
    @batch = Batch.find(params[:batch_id])
  end

  def archived
    authorize :batch, :index?
    @pagy, @batches = pagy_nil_safe(params, Batch.archived_by_date(current_user.account_id), items: LIMIT)
    render_partial("batches/archived_batch", collection: @batches, cached: true, as: :batch) if stale?(@batches)
  end

  def add
    authorize :batch
    @batch = Batch.find(params[:batch_id])
    @contact = Contact.find(params[:id])
    AddContactToGroup.call(@batch, current_user, @contact).result
    redirect_to batch_path(@batch), notice: 'Contact was successfully added.'
  end

  def remove
    authorize :batch
    @contact = Contact.find(params[:id])
    @batch = Batch.find(params[:batch_id])

    RemoveContactFromGroup.call(@batch, current_user, @contact).result
    redirect_to batches_path(batch_id: @batch.id), notice: 'Contact was successfully removed.'
  end

  def destroy
    authorize :batch
    DestroyGroup.call(current_user, @batch).result
    redirect_to batches_path, notice: 'Group was successfully destroyed.'
  end

  def update_bucket
    authorize @batch
    batch = UpdateBucket.call(@batch, params[:bucket], current_user).result
    @bucket_names = Batch.bucket_names_for(current_user.account)

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(batch, partial: 'batches/bucket',
                                                         locals: { batch: batch, bucket_names: @bucket_names })
      end
    end
  end

  private

  def set_batch
    @batch ||= Batch.find(params[:id] || params[:batch_id])
  end

  def batch_params
    params.require(:batch).permit(:name, :website, :jobboard, :about, :bucket, :linkedin, :twitter, :country, :city,
                                  :state, :address, :timezone, :people_count)
  end
end
