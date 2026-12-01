Rails.application.routes.draw do
  get "suspensions/edit"
  get "suspensions/update"
  get "suspensions/destroy"
  scope(:path => '/anaco') do
    # 1. Routes Active Storage (montées manuellement ici) #Attention enlever match 404 si on eleve ces routes
    #scope '/rails/active_storage' do
    #  get '/blobs/redirect/:signed_id/*filename', to: 'active_storage/blobs/redirect#show', as: :rails_service_blob
    #  get '/blobs/proxy/:signed_id/*filename', to: 'active_storage/blobs/proxy#show', as: :rails_service_blob_proxy
    #  get '/blobs/:signed_id/*filename', to: 'active_storage/blobs/redirect#show'
    #  get '/representations/redirect/:signed_blob_id/:variation_key/*filename', to: 'active_storage/representations/redirect#show', as: :rails_blob_representation
    #  get '/representations/proxy/:signed_blob_id/:variation_key/*filename', to: 'active_storage/representations/proxy#show', as: :rails_blob_representation_proxy
    #  get '/representations/:signed_blob_id/:variation_key/*filename', to: 'active_storage/representations/redirect#show'
    #  get '/disk/:encoded_key/*filename', to: 'active_storage/disk#show', as: :rails_disk_service
    #  put '/disk/:encoded_token', to: 'active_storage/disk#update', as: :update_rails_disk_service
    #  post '/direct_uploads', to: 'active_storage/direct_uploads#create', as: :rails_direct_uploads
    #end

    devise_for :admin_users, ActiveAdmin::Devise.config
    ActiveAdmin.routes(self)
    devise_for :users, path: '',
               path_names: { sign_in: 'connexion', sign_out: 'logout' },
               controllers: { sessions: 'sessions' }

    root 'pages#index'
    get 'utilisateurs' => 'users#index'
    post 'import_users' => 'users#import'
    post '/select_nom' => 'users#select_nom'

    get 'suivi_remplissage_schemas', to: 'users#suivi_remplissage_schemas'

    resources :bops do
      resources :avis, only: [:new, :create, :edit, :update, :destroy]
    end
    post 'import_bops' => 'bops#import'
    get 'export_bops' => 'bops#export'
    post 'filter_bop', to: 'bops#filter_bop'

    resources :missions
    resources :ministeres

    # resources :gestion_schemas, except: [:new, :create]
    resources :schemas, except: [:new, :create] do
      resources :gestion_schemas
      member do
        get 'confirm_delete' => "schemas#confirm_delete"
        get 'pdf_vision' => "schemas#pdf_vision"
      end
    end
    get 'schemas_remplissage' => "schemas#schemas_remplissage"
    get 'generate_schemas_pdf' => "schemas#generate_schemas_pdf"

    resources :programmes do
      resources :schemas, only: [:new, :create]
      member do
        get 'last_schema', to: 'programmes#show_last_schema'
        get 'avis', to: 'programmes#show_avis'
      end
    end
    post 'import_programmes' => 'programmes#import'

    resources :phases, only: [:index, :create, :update, :destroy]

    resources :avis, only: :show
    get 'bop_avis/:id' => 'avis#bop_avis', as: :consultation_bop_avis
    get 'historique' => 'avis#index'
    get 'consultation' => 'avis#consultation'
    get 'remplissage_avis' => 'avis#remplissage_avis'
    get 'suivi_remplissage_avis' => 'avis#suivi_remplissage'
    get 'restitutions' => 'avis#restitutions'
    post 'update_etat', to: 'avis#update_etat'
    get 'admin_back_up_avis', to: 'avis#admin_back_up_avis'
    post 'import_avis', to: 'avis#import'
    get 'export_avis', to: 'avis#export_avis'

    resources :actes do
      resources :suspensions do
        post :refus_suspension
        get :modal_delete
        get :modal_refus_suspension
      end
      collection do
        post :bulk_cloture
        get 'tableau_de_bord', to: 'actes#tableau_de_bord'
        get 'synthese_temporelle', to: 'actes#synthese_temporelle'
        get 'synthese_anomalies', to: 'actes#synthese_anomalies'
        get 'synthese_suspensions', to: 'actes#synthese_suspensions'
        get 'pdf_en_cours', to: 'actes#pdf_en_cours'
      end
      member do
        post :generate_pdf
        delete :delete_pdf
        get :export
        get :download_attachments
      end
    end
    get 'new_modal_acte', to: 'actes#new_modal', as: 'new_modal_acte'
    get 'show_modal_acte/:id', to: 'actes#show_modal', as: 'show_modal_acte'
    get 'modal_delete_acte/:id', to: 'actes#modal_delete', as: 'modal_delete_acte'
    get 'modal_pre_instruction/:id', to: 'actes#modal_pre_instruction', as: 'modal_pre_instruction'
    get 'modal_cloture_preinstruction_acte/:id', to: 'actes#modal_cloture_preinstruction', as: 'modal_cloture_preinstruction_acte'
    get 'renvoie_instruction/:id', to: 'actes#renvoie_instruction', as: 'renvoie_instruction'
    get 'modal_renvoie_validation/:id', to: 'actes#modal_renvoie_validation', as: 'modal_renvoie_validation'
    get 'validate_acte/:id', to: 'actes#validate_acte', as: 'validate_acte'
    get 'acte_actions/:id', to: 'actes#acte_actions', as: 'acte_actions'
    post 'cloture_pre_instruction/:id', to: 'actes#cloture_pre_instruction', as: 'cloture_pre_instruction'
    get 'check_chorus_number', to: 'actes#check_chorus_number'
    get 'synthese_users_actes', to: 'actes#synthese_utilisateurs'
    get 'admin_backup', to: 'actes#admin_backup', as: 'admin_backup'
    post 'admin_backup/generate', to: 'actes#generate_backup', as: 'generate_backup'
    get 'admin_backup/:id/download', to: 'actes#download_backup', as: 'download_backup'
    delete 'admin_backup/:id', to: 'actes#destroy_backup', as: 'destroy_backup'
    get 'admin_backup/export_organisme_2026', to: 'actes#export_organisme_2026', as: 'export_organisme_2026'
    post 'admin_backup/import_from_backup', to: 'actes#import_from_backup', as: 'import_from_backup'
    post 'admin_backup/import_historique', to: 'actes#import_historique', as: 'import_historique'
    delete 'blobs/:signed_id', to: 'attachments#destroy', as: 'purge_blob'
    get 'actes_historique', to: 'actes#historique'
    get 'ajout_actes', to: 'actes#ajout_actes'
    post 'import_actes', to: 'actes#import'
    post 'import_actes_organismes', to: 'actes#import_actes_organismes'
    delete 'delete_user_actes_year', to: 'actes#delete_user_actes_year', as: 'delete_user_actes_year'

    resources :centre_financiers, only: [:new, :destroy]
    post 'import_cf', to: 'centre_financiers#import'
    get '/centre_financiers/autocomplete', to: 'centre_financiers#autocomplete'
    get 'export_cf', to: 'centre_financiers#export', as: 'export_cf'

    resources :organismes, only: [:new, :index]
    post 'import_organismes', to: 'organismes#import'
    get 'export_organismes', to: 'organismes#export'
    get '/organismes/autocomplete', to: 'organismes#autocomplete'

    get '/mentions-legales', to: 'pages#mentions_legales'
    get '/donnees-personnelles', to: 'pages#donnees_personnelles'
    get '/accessibilite', to: 'pages#accessibilite'
    get '/plan', to: 'pages#plan'
    get '/faq', to: 'pages#faq'
    # routes pages erreurs
    match '/500', via: :all, to: 'errors#error_500'
    match '/404', via: :all, to: 'errors#error_404'
    match '/503', via: :all, to: 'errors#error_503'
    #match '*path', to: 'errors#error_404', via: :all #commenté car sinon pb routes pour active storage loadé apres 404 et renvoie automatiquement vers 404
  end
  get '/', to: redirect('/anaco')
  # get '/500', to: redirect('/anaco/500')
  # get '/*path', to: redirect('/anaco')
end
