require "net/http"

class GamesController < ApplicationController
  def new
    @letters = ("A".."Z").to_a.sample(10)
  end

  def score
    @letters = params[:letters].split("")
    @word = params[:word].upcase

    if !valid_word?(@word, @letters)
      @message = "Sorry but #{@word} can't be built out of #{@letters.join(', ')}"
    elsif !valid_english_word?(@word)
      @message = "Sorry but #{@word} does not seem to be a valid English word..."
    else
      @score = @word.length
      @message = "Congratulations! #{@word} is a valid English word!"
    end
  end

  private

  def valid_word?(word, letters)
    available = letters.dup
    word.chars.all? do |char|
      available.delete_at(available.index(char) || available.length)
    end
  end

  def valid_english_word?(word)
    url = URI("https://api.dictionaryapi.dev/api/v2/entries/en/#{word.downcase}")
    http = Net::HTTP.new(url.host, url.port)
    http.use_ssl = true
    http.verify_mode = OpenSSL::SSL::VERIFY_NONE
    request = Net::HTTP::Get.new(url)
    response = http.request(request)
    response.code == "200"
  end
end
