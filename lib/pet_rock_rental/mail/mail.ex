defmodule PetRockRental.Mail.Mail do
  use Ash.Resource,
    otp_app: :pet_rock_rental,
    domain: PetRockRental.Mail,
    data_layer: AshPostgres.DataLayer,
    extensions: [AshOban, AshStateMachine]

  @mail_create_accepts [:from, :to, :subject, :cc, :bcc, :body, :reply_to, :headers]

  postgres do
    table "mails"
    repo PetRockRental.Repo
  end

  oban do
    triggers do
      trigger :send do
        action :send
        queue :default
        scheduler_cron "*/15 * * * *"
        where expr(
          state == :queued
          and (
            is_nil(scheduled_datetime)
            or scheduled_datetime < now()
            and scheduled_datetime > datetime_add(now(), -15, :minute)))
        worker_module_name PetRockRental.Mail.Mail.AshOban.Worker.Send
        scheduler_module_name PetRockRental.Mail.Mail.AshOban.Scheduler.Send
        read_action :attrs_for_send
      end
    end
  end

  state_machine do
    initial_states [:pending, :queued]
    default_initial_state :pending

    transitions do
      transition :dequeue, from: :queued, to: :pending
      transition :undraft, from: :pending, to: :queued
      transition :schedule, from: :pending, to: :queued
      transition :send, from: [:pending, :queued], to: [:sent, :failed_to_send]
    end
  end

  actions do
    defaults [:read]

    read :attrs_for_send do
      pagination [keyset?: true, offset?: true, countable: true, required?: false]
      prepare build(select: [:from, :to, :subject, :cc, :bcc, :body, :reply_to, :headers, :state])
    end

    create :draft do
      accept @mail_create_accepts
    end

    create :enqueue do
      accept @mail_create_accepts
      argument :to, :union,
        constraints: [
          types: [
            mailbox: [
              type: PetRockRental.Types.Mailbox,
            ],
            mailboxes: [
              type: {:array, PetRockRental.Types.Mailbox},
            ]
          ]
        ]
      change transition_state(:queued)
    end

    update :dequeue do
      change set_attribute(:scheduled_datetime, nil)
      change transition_state(:pending)
    end

    update :undraft do
      change transition_state(:queued)
    end

    update :schedule do
      accept [:scheduled_datetime]
      require_attributes [:scheduled_datetime]
      change transition_state(:queued)
    end

    update :send do
      require_atomic? false
      change PetRockRental.Mail.Changes.SendMail
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :from, PetRockRental.Types.Mailbox do
      allow_nil? false
    end

    attribute :to, {:array, PetRockRental.Types.Mailbox} do
      allow_nil? false
    end

    attribute :subject, :string do
      allow_nil? false
    end

    attribute :cc, {:array, PetRockRental.Types.Mailbox}
    attribute :bcc, {:array, PetRockRental.Types.Mailbox}

    attribute :body, :string do
      allow_nil? false
    end

    attribute :reply_to, PetRockRental.Types.Mailbox

    attribute :headers, :map

    attribute :scheduled_datetime, :datetime

    create_timestamp :inserted_at
    update_timestamp :updated_at
  end
end
