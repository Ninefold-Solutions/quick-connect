class Batch::BatchGroupLabelsController < BaseController
  before_action :set_batch
  before_action :set_group_label

  def create
    authorize @batch, :edit?
    @batch.group_labels << @group_label unless @batch.group_labels.include?(@group_label)
    @batch.save!
    render_response
  end

  def destroy
    authorize @batch, :edit?
    @batch.group_labels.destroy(@group_label)
    render_response
  end

  private

  def set_batch
    @batch ||= Batch.find(params[:batch_id])
  end

  def set_group_label
    @group_label ||= GroupLabel.find(params[:id])
  end

  def render_response
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.update(
          :batch_group_labels,
          partial: "batches/group_labels",
          locals: {
            batch: @batch,
            batch_group_labels: @batch.group_labels,
            group_labels: GroupLabel.all.order(:name)
          }
        )
      end
    end
  end
end
