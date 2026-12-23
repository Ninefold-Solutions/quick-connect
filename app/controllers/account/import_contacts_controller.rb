class Account::ImportContactsController < Account::BaseController
  def index
    authorize :account, :contacts?
    respond_to do |format|
      format.html
      format.csv { send_data Contact.sample, filename: "contacts-sample.csv" }
    end
  end

  def sample
    authorize :account, :contacts?
    respond_to do |format|
      format.html
      format.csv { send_data Contact.sample, filename: "contacts-sample.csv" }
    end
  end

  def import
    authorize :account, :contacts?
    @contacts = []

    respond_to do |format|
      if params[:contact]
        @contacts = Contact.import(file_params[:filename], current_user)

        if params[:commit]
          imported_count = Contact.save_all(@contacts)
          record_import_event(imported_count)
          format.html { redirect_to account_import_contacts_path, **import_redirect_options(imported_count) }
        else
          format.turbo_stream do
            render turbo_stream: turbo_stream.update(:imported_contacts, partial: "account/import_contacts/contact", locals: { contacts: @contacts })
          end
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(:form, partial: "account/import_contacts/form", locals: { messages: "Please upload file" })
        end
      end
    end
  end

  private

  def file_params
    params.require(:contact).permit(:filename)
  end

  def record_import_event(imported_count)
    return unless imported_count > 0

    noun = imported_count == 1 ? "contact" : "contacts"
    Event.create(user: current_user, action: "imported", action_for_context: "imported #{imported_count} #{noun} via csv")
  end

  def import_redirect_options(imported_count)
    return { alert: "There were no contacts imported from your file" } unless imported_count > 0

    noun = imported_count == 1 ? "contact" : "contacts"
    { notice: "Imported #{imported_count} #{noun}" }
  end
end
