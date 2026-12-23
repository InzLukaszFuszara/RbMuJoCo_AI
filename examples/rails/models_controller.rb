# frozen_string_literal: true

# Every page is one model.
class ModelsController < ActionController::Base
  MODELS = %w[pendulum shapes broken].freeze

  OPTIONS = "autoplay: params[:autoplay] != 'false', style: 'max-width: 800px'"

  LAYOUT = <<~ERB
    <!DOCTYPE html>
    <html lang="<%= params.fetch(:lang, 'en') %>">
      <meta charset="utf-8">
      <title>rb_mujoco</title>
      <body style="margin: 24px; font-family: sans-serif">
        <h1>rb_mujoco</h1>
        <p><% ModelsController::MODELS.each do |name| %><%= link_to name, model_path(name) %> <% end %><%= link_to 'xml', '/xml' %></p>
        <%= yield %>
      </body>
    </html>
  ERB

  def show
    render_viewer "<%= mujoco_viewer '/models/#{MODELS.find { |name| name == params[:id] }}.xml', #{OPTIONS} %>"
  end

  # The server writes the model, here with as many balls as the address asks for.
  def xml
    balls = Array.new(params.fetch(:balls, 5).to_i.clamp(1, 50)) do |index|
      %(<body pos="#{index * 0.02} 0 #{1 + (index * 0.3)}"><freejoint/><geom size=".1" rgba=".9 .5 .1 1"/></body>)
    end
    @xml = <<~XML
      <mujoco>
        <worldbody><light pos="0 0 5"/><geom type="plane" size="2 2 .1"/>#{balls.join}</worldbody>
      </mujoco>
    XML
    render_viewer "<%= mujoco_viewer xml: @xml, #{OPTIONS} %>"
  end

  private

  def render_viewer(view) = render(inline: LAYOUT.sub('<%= yield %>', view))
end
