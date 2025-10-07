class WeatherController < ApplicationController
  skip_before_action :verify_authenticity_token
  def index
  end

  def show
    zip_code = params[:zip_code]
    api_key = "75ce025965bea81b8af131e0430c9014"

    url = "http://api.openweathermap.org/geo/1.0/zip?zip=#{zip_code},MX&appid=#{api_key}"
    geo_response = HTTParty.get(url)

    render json: {error: "Codigo postal no encontrado"}, status: :bad_request if response.code == 404

    if response.code != 200
      lat = geo_response.parsed_response["lat"]
      lon = geo_response.parsed_response["lon"]

      url = "https://api.openweathermap.org/data/2.5/weather?lat=#{lat}&lon=#{lon}&lang=ES&appid=#{api_key}&units=metric"
      response = HTTParty.get(url)
      zona_horarioa =  response.parsed_response["timezone"] /3600
      zona_horaria_utc = format("%+03d:00", zona_horarioa)
      render json: {
        "codigo_postal": zip_code,
        "latitud": lat,
        "longitud": lon,
        "clima": response.parsed_response["weather"][0]["description"],
        "temperatura": response.parsed_response["main"]["temp"],
        "temperatura_se_siente_como": response.parsed_response["main"]["feels_like"],
        "amanecer": Time.at(response.parsed_response["sys"]["sunrise"]).strftime("%H:%M:%S"),
        "atardecer": Time.at(response.parsed_response["sys"]["sunset"]).strftime("%H:%M:%S"),
        "zona_horaria": zona_horaria_utc
      }, status: :ok
      #
    end
  end
end
