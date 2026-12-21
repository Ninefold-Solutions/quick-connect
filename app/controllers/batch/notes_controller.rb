class Batch::NotesController < BaseController
  before_action :set_batch
  before_action :set_note, only: %i[edit update destroy]
  after_action :verify_authorized

  def index
    authorize [@batch, Note]
    @contacts = @batch.contacts.order(first_name: :asc)
    @note = Note.new
    @bucket_names = Batch.bucket_names_for(current_user.account)

    @pagy, @notes = pagy_nil_safe(params, @batch.notes.includes(:user).order(created_at: :desc), items: LIMIT)
  end

  def create
    authorize [@batch, Note]
    @note = AddBatchNote.call(note_params, current_user, @batch).result

    respond_to do |format|
      if @note.persisted?
        format.turbo_stream do
          render turbo_stream: turbo_stream.prepend(:notes, partial: 'batch/notes/note', locals: { note: @note }) +
                               turbo_stream.replace(Note.new, partial: 'batch/notes/form', locals: { note: Note.new })
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(Note.new, partial: 'batch/notes/form', locals: { note: @note })
        end
      end
    end
  end

  def edit
    authorize [@batch, @note]
  end

  def update
    authorize [@batch, @note]

    respond_to do |format|
      if @note.update(note_params)
        Event.where(trackable: @note).touch_all
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@note, partial: 'batch/notes/note', locals: { note: @note })
        end
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@note, template: 'batch/notes/edit', locals: { note: @note })
        end
      end
    end
  end

  def destroy
    authorize [@batch, @note]
    @note.destroy
    respond_to do |format|
      format.turbo_stream { render turbo_stream: turbo_stream.remove(@note) }
    end
  end

  private

  LIMIT = 10

  def set_batch
    @batch = Batch.find(params[:batch_id])
  end

  def set_note
    @note = @batch.notes.find(params[:id])
  end

  def note_params
    params.require(:note).permit(:body)
  end
end
