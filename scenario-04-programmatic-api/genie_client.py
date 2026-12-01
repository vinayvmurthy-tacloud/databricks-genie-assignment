import os
from databricks.sdk import WorkspaceClient


def print_message_details(label, msg):
    print(f"\n=== {label} ===")
    if getattr(msg, "content", None):
        print("Response:", msg.content)
    for idx, attachment in enumerate(getattr(msg, "attachments", None) or [], start=1):
        text_att = getattr(attachment, "text", None)
        if text_att and getattr(text_att, "content", None):
            print(f"Note [{idx}]:", text_att.content)
        query_att = getattr(attachment, "query", None)
        if query_att and getattr(query_att, "query", None):
            print(f"Generated SQL [{idx}]:\n{query_att.query}")


def main():
    space_id = os.environ["GENIE_SPACE_ID"]
    w = WorkspaceClient()

    # 1. Start a conversation and wait for Genie to finish
    first_msg = w.genie.start_conversation_and_wait(
        space_id=space_id,
        content="How many total orders are in the dataset?",
    )
    conversation_id = first_msg.conversation_id
    print("Conversation ID:", conversation_id)
    print_message_details("Initial Question", first_msg)

    # 2. Ask a follow-up question in the SAME conversation thread
    followup_msg = w.genie.create_message_and_wait(
        space_id=space_id,
        conversation_id=conversation_id,
        content="Break that down by order_status and show the count for each.",
    )
    print_message_details("Follow-up Question", followup_msg)


if __name__ == "__main__":
    main()
