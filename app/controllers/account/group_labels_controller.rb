class Account::GroupLabelsController < Account::BaseController
  before_action :set_group_label, only: %i[edit update destroy]

  def index
    authorize :account
    @group_labels = GroupLabel.all.order(:name).order(created_at: :desc)
    @group_label = GroupLabel.new
    fresh_when @group_labels
  end

  def edit
    authorize :account
  end

  def create
    authorize :account
    @group_label = GroupLabel.new(group_label_params)

    respond_to do |format|
      if @group_label.save
        format.turbo_stream do
          render turbo_stream: turbo_stream.prepend(:group_labels, partial: "account/group_labels/group_label", locals: { group_label: @group_label }) +
                               turbo_stream.replace(GroupLabel.new, partial: "account/group_labels/form", locals: { group_label: GroupLabel.new, message: "Group label was created successfully." })
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(GroupLabel.new, partial: "account/group_labels/form", locals: { group_label: @group_label })
        end
      end
    end
  end

  def update
    authorize :account

    respond_to do |format|
      if @group_label.update(group_label_params)
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@group_label, partial: "account/group_labels/group_label", locals: { group_label: @group_label })
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@group_label, template: "account/group_labels/edit", locals: { group_label: @group_label, messages: @group_label.errors.full_messages })
        end
      end
    end
  end

  def destroy
    authorize :account
    @group_label.destroy

    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(@group_label) }
    end
  end

  private

  def set_group_label
    @group_label ||= GroupLabel.find(params[:id])
  end

  def group_label_params
    params.require(:group_label).permit(:color, :name)
  end
end
