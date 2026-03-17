FROM ruby:3.2

# Install system dependencies
RUN apt-get update -qq && apt-get install -y \
  build-essential \
  libpq-dev \
  nodejs \
  git \
  curl \
  gnupg \
  lsb-release \
  ca-certificates

# Install Yarn (modern method)
RUN curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg | gpg --dearmor -o /usr/share/keyrings/yarn-archive-keyring.gpg \
 && echo "deb [signed-by=/usr/share/keyrings/yarn-archive-keyring.gpg] https://dl.yarnpkg.com/debian stable main" \
    | tee /etc/apt/sources.list.d/yarn.list \
 && apt-get update -qq && apt-get install -y yarn

# Set working directory
WORKDIR /app

# Copy Gemfiles and install
COPY Gemfile Gemfile.lock ./
RUN bundle install

# Copy the Rails app
COPY . .

# Copy entrypoint script
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh

# Start app
ENTRYPOINT ["entrypoint.sh"]