defmodule OrangeCmsWeb.UserRegistrationLive do
  @moduledoc false
  use OrangeCmsWeb, :live_view

  alias OrangeCms.Accounts
  alias OrangeCms.Accounts.User

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50 flex items-center justify-center p-4">
      <div class="w-full max-w-sm">
        <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-8 space-y-6">
          <div class="flex flex-col items-center text-center space-y-2">
            
            <h1 class="text-2xl font-bold tracking-tight text-gray-900">Create account</h1>
            <p class="text-sm text-gray-500">Enter your details to get started.</p>
          </div>

          <.form
            for={@form}
            id="registration_form"
            phx-submit="save"
            phx-change="validate"
            phx-trigger-action={@trigger_submit}
            action={~p"/log_in?_action=registered"}
            method="post"
            class="space-y-4"
          >
            <p :if={@check_errors} class="text-sm text-red-500 text-center">
              Oops, something went wrong! Please check the errors below.
            </p>

            <div class="space-y-1.5">
              <label for={@form[:email].id} class="text-sm font-medium text-gray-700">Email</label>
              <input
                type="email"
                id={@form[:email].id}
                name={@form[:email].name}
                value={@form[:email].value}
                placeholder="Enter your Email"
                class={[
                  "flex h-10 w-full rounded-md border bg-white px-3 py-2 text-sm placeholder:text-gray-400 focus-visible:outline-none focus-visible:ring-1 transition-colors",
                  if(@form[:email].errors == [],
                    do: "border-gray-200 focus-visible:ring-gray-900",
                    else: "border-red-400 focus-visible:ring-red-500 bg-red-50"
                  )
                ]}
                required
                autocomplete="email"
                phx-debounce="blur"
              />
              <p :for={msg <- Enum.map(@form[:email].errors, &OrangeCmsWeb.CoreComponents.translate_error(&1))} class="text-xs text-red-500">
                <%= msg %>
              </p>
            </div>

            <div class="space-y-1.5">
              <label for={@form[:password].id} class="text-sm font-medium text-gray-700">Password</label>
              <div class="relative">
                <input
                  type="password"
                  id={@form[:password].id}
                  name={@form[:password].name}
                  value={@form[:password].value}
                  placeholder="Enter your password"
                  class={[
                    "flex h-10 w-full rounded-md border bg-white px-3 py-2 pr-10 text-sm placeholder:text-gray-400 focus-visible:outline-none focus-visible:ring-1 transition-colors",
                    if(@form[:password].errors == [],
                      do: "border-gray-200 focus-visible:ring-gray-900",
                      else: "border-red-400 focus-visible:ring-red-500 bg-red-50"
                    )
                  ]}
                  required
                  autocomplete="new-password"
                  phx-debounce="blur"
                />
                <button
                  type="button"
                  class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  onclick="(function(b){var id=b.closest('.relative').querySelector('input').id;var i=document.getElementById(id);var on=b.querySelector('.eye-on');var off=b.querySelector('.eye-off');if(i.type==='password'){i.type='text';on.classList.add('hidden');off.classList.remove('hidden')}else{i.type='password';on.classList.remove('hidden');off.classList.add('hidden')}})(this)"
                  aria-label="Toggle password visibility"
                >
                  <.icon name="eye" class="eye-on w-4 h-4" />
                  <.icon name="eye-slash" class="eye-off w-4 h-4 hidden" />
                </button>
              </div>
              <p :for={msg <- Enum.map(@form[:password].errors, &OrangeCmsWeb.CoreComponents.translate_error(&1))} class="text-xs text-red-500">
                <%= msg %>
              </p>
            </div>

            <button
              type="submit"
              phx-disable-with="Creating account..."
              class="w-full h-10 rounded-md bg-gray-900 text-white text-sm font-medium hover:bg-gray-800 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-gray-900 focus-visible:ring-offset-2"
            >
              Create account
            </button>
          </.form>

          <p class="text-center text-sm text-gray-500">
            Already have an account?
            <.link navigate={~p"/log_in"} class="font-semibold text-gray-900 hover:underline">
              Log in
            </.link>
          </p>
        </div>
      </div>
    </div>
    """
  end

  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_registration(%User{})

    socket =
      socket
      |> assign(trigger_submit: false, check_errors: false)
      |> assign_form(changeset)

    {:ok, socket, temporary_assigns: [form: nil]}
  end

  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        {:ok, _} =
          Accounts.deliver_user_confirmation_instructions(
            user.email,
            &url(~p"/users/confirm/#{&1}")
          )

        changeset = Accounts.change_user_registration(user)
        {:noreply, socket |> assign(trigger_submit: true) |> assign_form(changeset)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, socket |> assign(check_errors: true) |> assign_form(changeset)}
    end
  end

  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_registration(%User{}, user_params)
    {:noreply, assign_form(socket, Map.put(changeset, :action, :validate))}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")

    if changeset.valid? do
      assign(socket, form: form, check_errors: false)
    else
      assign(socket, form: form)
    end
  end
end
