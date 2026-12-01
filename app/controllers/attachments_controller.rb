class AttachmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :authenticate_admin!

  # Supprime (purge) un blob ActiveStorage corrompu/illisible directement depuis
  # la page de consultation. Réservé aux admins. Le blob est identifié par son
  # signed_id (pas d'énumération d'ids bruts).
  #
  # Important : le blob est encore rattaché au rich text via `embeds`. Purger le
  # blob directement viole la contrainte de clé étrangère (attachments -> blobs)
  # et `Blob#purge` avale silencieusement cette erreur, laissant le blob en place.
  # On purge donc la (les) pièce(s) jointe(s), ce qui supprime le lien embed puis
  # le blob devenu orphelin et le fichier dans GCS.
  def destroy
    blob = ActiveStorage::Blob.find_signed!(params[:signed_id])
    if blob.attachments.exists?
      blob.attachments.each(&:purge)
    else
      blob.purge
    end
    redirect_back fallback_location: root_path, notice: "Pièce jointe corrompue supprimée."
  rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound
    redirect_back fallback_location: root_path, alert: "Pièce jointe introuvable ou déjà supprimée."
  end
end
