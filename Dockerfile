# Use the official Python 3.9 image from AWS Public ECR
FROM public.ecr.aws/docker/library/python:3.9-slim

# Set the working directory inside the container to /app
WORKDIR /app

# Copy the current directory contents (app.py, requirements.txt) into the container at /app
COPY . /app

# Install Flask (You can also use: RUN pip install -r requirements.txt)
RUN pip install flask

# Expose port 5000 to the outside world (Default Flask port)
EXPOSE 5000

# Run app.py when the container launches
CMD ["python", "app.py"]