class Account::ImportBatchesController < Account::BaseController
  def index
    authorize :account, :batches?
    respond_to do |format|
      format.html
      format.csv { send_data Batch.sample, filename: "batches-sample.csv" }
    end
  end

  def import
    authorize :account, :batches?
    @batches = []

    respond_to do |format|
      if params[:batch]
        @batches = Batch.import(file_params[:filename], current_user)

        if params[:commit]
          imported_count = Batch.save_all(@batches)
          record_import_event(imported_count)
          format.html { redirect_to account_import_batches_path, **import_redirect_options(imported_count) }
        else
          format.turbo_stream do
            render turbo_stream: turbo_stream.update(:imported_batches, partial: "account/import_batches/batch", locals: { batches: @batches })
          end
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(:form, partial: "account/import_batches/form", locals: { messages: "Please upload file" })
        end
      end
    end
  end

  private

  def file_params
    params.require(:batch).permit(:filename)
  end

  def record_import_event(imported_count)
    return unless imported_count > 0

    noun = imported_count == 1 ? "batch" : "batches"
    Event.create(user: current_user, action: "imported", action_for_context: "imported #{imported_count} #{noun} via csv")
  end

  def import_redirect_options(imported_count)
    return { alert: "There were no batches imported from your file" } unless imported_count > 0

    noun = imported_count == 1 ? "batch" : "batches"
    { notice: "Imported #{imported_count} #{noun}" }
  end
end
