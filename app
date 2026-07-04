import streamlit as st
import yfinance as yf
import pandas as pd
import plotly.express as px

st.set_page_config(
    page_title="Stock Price Viewer",
    page_icon="📈",
    layout="wide"
)

st.title("📈 Stock Price Viewer")

ticker = st.text_input(
    "Enter Stock Symbol",
    value="AAPL"
).upper()

period_options = {
    "1 Month": "1mo",
    "3 Months": "3mo",
    "6 Months": "6mo",
    "1 Year": "1y",
    "2 Years": "2y",
    "5 Years": "5y",
    "10 Years": "10y",
    "Max": "max"
}

selected_period = st.selectbox(
    "Select Time Period",
    list(period_options.keys())
)

if st.button("Fetch Data"):

    with st.spinner("Downloading stock data..."):

        df = yf.download(
            ticker,
            period=period_options[selected_period],
            progress=False,
            auto_adjust=True
        )

    if df.empty:
        st.error("No data found. Please check the ticker symbol.")
    else:

        df = df.reset_index()

        fig = px.line(
            df,
            x="Date",
            y="Close",
            title=f"{ticker} Closing Price ({selected_period})"
        )

        fig.update_layout(
            xaxis_title="Date",
            yaxis_title="Closing Price",
            hovermode="x unified"
        )

        st.plotly_chart(fig, use_container_width=True)

        st.subheader("Latest Data")

        st.dataframe(
            df.tail(10),
            use_container_width=True
        )

        st.download_button(
            "Download CSV",
            df.to_csv(index=False),
            file_name=f"{ticker}_{period_options[selected_period]}.csv",
            mime="text/csv"
        )
