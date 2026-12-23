# frozen_string_literal: true

module MuJoCo
  module Viewer
    # Helper for the views of Ruby on Rails.
    module Helper
      # Shows a model in the browser, where MuJoCo runs as WebAssembly. The server does not need the MuJoCo library.
      #
      #   <%= mujoco_viewer '/models/arm.xml' %>
      #   <%= mujoco_viewer xml: @arm.to_mjcf, autoplay: false, class: 'arm', style: 'height: 480px' %>
      #
      # +model+ is the address of an MJCF file or its name in the asset pipeline. The browser also downloads
      # the meshes, textures and other files that the model names. +xml+ is the text of a model. Other options become
      # HTML attributes, also +base+, the address that the files named in +xml+ are relative to.
      def mujoco_viewer(model = nil, xml: nil, autoplay: true, controls: true, **attributes)
        raise ArgumentError, 'give either the address of a model or xml:' unless model.nil? ^ xml.nil?

        script = tag.script(src: "#{main_app.rb_mujoco_path}#{Assets::PREFIX}viewer.js", type: 'module',
                            nonce: try(:content_security_policy_nonce))
        model &&= asset_path(model)
        script + content_tag('mujoco-viewer', nil, **attributes, model:, xml:,
                                                                 autoplay: autoplay ? '' : nil,
                                                                 controls: controls ? '' : nil)
      end
    end
  end
end
