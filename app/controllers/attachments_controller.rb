class AttachmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :authenticate_admin!

  # Supprime (purge) un blob ActiveStorage corrompu/illisible directement depuis
  # la page de consultation. Réservé aux admins. Le blob est identifié par son
  # signed_id (pas d'énumération d'ids bruts).
  def destroy
    blob = ActiveStorage::Blob.find_signed!(params[:signed_id])
    blob.purge
    redirect_back fallback_location: root_path, notice: "Pièce jointe corrompue supprimée."
  rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound
    redirect_back fallback_location: root_path, alert: "Pièce jointe introuvable ou déjà supprimée."
  end
end
