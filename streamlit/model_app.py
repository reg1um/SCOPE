import streamlit as st
import joblib
import pandas as pd

# Load model
model = joblib.load('../regression.joblib')
# App title
st.title("ML Model Deployment")
# Input options
st.sidebar.header("Input Features")
def user_input():
    feature_1 = st.sidebar.number_input("Size", value=0, min_value=0)
    feature_2 = st.sidebar.number_input("Number of Bedrooms", value=0, min_value=0)
    feature_3 = st.sidebar.checkbox("Has a Garden", value=False)
    return pd.DataFrame([[feature_1, feature_2, feature_3]])
input_df = user_input()

# Prediction
if st.button("Predict"):
    prediction = model.predict(input_df)
    st.write("### Prediction:", prediction)
