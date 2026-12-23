class AccountPolicy < Struct.new(:user, :account)
  def index?
    true
  end

  def edit?
    true
  end

  def create?
    true
  end

  def destroy?
    true
  end

  def update?
    true
  end

  def account?
    true
  end

  def preferences?
    true
  end

  def contacts?
    true
  end

  def batches?
    true
  end

  def new?
    true
  end

  def deactivate?
    true
  end

  def activate?
    true
  end

  def users?
    user.account.owner_id == user.id
  end

  def show?
    true
  end
end
