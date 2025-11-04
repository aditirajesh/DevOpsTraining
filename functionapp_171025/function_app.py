import logging
import azure.functions as func

app = func.FunctionApp()

# Fires when a blob is created or updated in the container "incoming"
# Set "AzureWebJobsStorage" to your Storage Account connection string
@app.function_name(name="on_blob_change")
@app.blob_trigger(
    arg_name="blob",
    path="incoming/{name}",
    connection="AzureWebJobsStorage",
)
def on_blob_change(blob: func.InputStream):
    # Basic metadata
    blob_name = blob.name          # e.g., "incoming/yourfile.csv"
    blob_size = blob.length        # bytes
    blob_uri  = getattr(blob, "uri", "(uri not available)")

    # Your “notification” via logs/prints
    logging.info(f"[NOTIFY] New/updated blob detected: {blob_name} | {blob_size} bytes | {blob_uri}")
    print(f"[NOTIFY] New/updated blob detected: {blob_name} | {blob_size} bytes | {blob_uri}")

    # If you want to read the content (optional; beware large files)
    # content = blob.read()
    # logging.info(f"[DEBUG] First 100 bytes: {content[:100]}")
