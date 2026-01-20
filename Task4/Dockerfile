FROM hashicorp/terraform:latest

# Install Docker CLI to enable communication with host Docker daemon
RUN apk add --no-cache docker-cli

# Set working directory
WORKDIR /terraform

# Copy Terraform configuration files
COPY main.tf variables.tf outputs.tf terraform.tfvars ./

# Create .terraformrc to configure the Docker provider with Russian mirror
RUN echo 'provider_installation {' > .terraformrc && \
    echo '  network_mirror {' >> .terraformrc && \
    echo '    url = "https://terraform-registry-mirror.ru/"' >> .terraformrc && \
    echo '  }' >> .terraformrc && \
    echo '  direct {' >> .terraformrc && \
    echo '    exclude = ["registry.terraform.io/hashicorp/docker"]' >> .terraformrc && \
    echo '  }' >> .terraformrc && \
    echo '}' >> .terraformrc

# Set the terraform config file location
ENV TF_CLI_CONFIG_FILE="/terraform/.terraformrc"

# Set entrypoint to terraform to allow command override
ENTRYPOINT ["terraform"]
