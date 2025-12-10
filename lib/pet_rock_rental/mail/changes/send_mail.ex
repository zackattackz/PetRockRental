defmodule PetRockRental.Mail.Changes.SendMail do
  use Ash.Resource.Change

  import Swoosh.Email

  alias PetRockRental.Mailer

  @impl true
  def change(changeset, _opts, _context) do
    Ash.Changeset.before_action(changeset, fn changeset ->
      # Required params
      rec_from = Ash.Changeset.get_argument_or_attribute(changeset, :from)
      rec_to = Ash.Changeset.get_argument_or_attribute(changeset, :to)
      rec_subject = Ash.Changeset.get_argument_or_attribute(changeset, :subject)
      rec_body = Ash.Changeset.get_argument_or_attribute(changeset, :subject)

      email =
        new()
        |> from(rec_from)
        |> to(rec_to)
        |> subject(rec_subject)
        |> html_body(rec_body)

      # Optional params
      rec_cc = Ash.Changeset.get_argument_or_attribute(changeset, :cc)
      rec_bcc = Ash.Changeset.get_argument_or_attribute(changeset, :bcc)
      rec_reply_to = Ash.Changeset.get_argument_or_attribute(changeset, :reply_to)
      rec_headers = Ash.Changeset.get_argument_or_attribute(changeset, :headers)

      email = if rec_cc do
        cc(email, rec_cc)
      else
        email
      end
      email = if rec_bcc do
        bcc(email, rec_bcc)
      else
        email
      end
      email = if rec_reply_to do
        reply_to(email, rec_reply_to)
      else
        email
      end
      email = if rec_headers do
        Enum.reduce(rec_headers, email, fn {name, value}, email ->
          header(email, name, value)
        end)
      else
        email
      end

      case Mailer.deliver(email) do
        {:ok, response} ->
          IO.inspect(response, label: "email response")
          AshStateMachine.transition_state(changeset, :sent)
        {:error, reason} ->
          IO.inspect(reason, label: "email error reason")
          AshStateMachine.transition_state(changeset, :failed_to_send)
      end
    end)
  end
end
