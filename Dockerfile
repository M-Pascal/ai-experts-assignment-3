FROM python:3.11-slim

# Setting the working directory inside the container
WORKDIR /app

# Installing dependencies
COPY requirements.txt .

# Using --no-cache-dir to reduce image size
RUN pip install --no-cache-dir -r requirements.txt

# Copying the rest of the application code
COPY . .

# Running pytest with verbose output
CMD ["python", "-m", "pytest", "-v"]
