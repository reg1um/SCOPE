FROM python:3.10


WORKDIR /code


COPY step1/requirements.txt /code/requirements.txt


RUN pip install --no-cache-dir --upgrade -r /code/requirements.txt


COPY step1/app.py /code/app.py
COPY regression.joblib /code/regression.joblib


CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "80"]
