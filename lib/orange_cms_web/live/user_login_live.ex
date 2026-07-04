defmodule OrangeCmsWeb.UserLoginLive do
  @moduledoc false
  use OrangeCmsWeb, :live_view

  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-50 flex items-center justify-center p-4">
      <div class="w-full max-w-sm">
        <div class="bg-white rounded-2xl shadow-sm border border-gray-100 p-8 space-y-6">
          <div class="flex flex-col items-center text-center space-y-2">
            
            <h1 class="text-2xl font-bold tracking-tight text-gray-900">Login</h1>
            <p class="text-sm text-gray-500">Enter your details to login.</p>
          </div>

          <.form for={@form} id="login_form" action={~p"/log_in"} phx-update="ignore" class="space-y-4">
            <div class="space-y-1.5">
              <label for="user_email" class="text-sm font-medium text-gray-700">Email</label>
              <input
                type="email"
                id="user_email"
                name="user[email]"
                value={@form[:email].value}
                placeholder="Enter your Email"
                class="flex h-10 w-full rounded-md border border-gray-200 bg-white px-3 py-2 text-sm placeholder:text-gray-400 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-gray-900 transition-colors"
                required
                autocomplete="email"
              />
            </div>

            <div class="space-y-1.5">
              <div class="flex justify-between items-center">
                <label for="user_password" class="text-sm font-medium text-gray-700">Password</label>
                <.link href={~p"/users/reset_password"} class="text-xs text-gray-500 hover:text-gray-800 transition-colors">
                  Forgot password?
                </.link>
              </div>
              <div class="relative">
                <input
                  type="password"
                  id="user_password"
                  name="user[password]"
                  placeholder="Enter your password"
                  class="flex h-10 w-full rounded-md border border-gray-200 bg-white px-3 py-2 pr-10 text-sm placeholder:text-gray-400 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-gray-900 transition-colors"
                  required
                  autocomplete="current-password"
                />
                <button
                  type="button"
                  class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
                  onclick="(function(b){var i=document.getElementById('user_password');var on=b.querySelector('.eye-on');var off=b.querySelector('.eye-off');if(i.type==='password'){i.type='text';on.classList.add('hidden');off.classList.remove('hidden')}else{i.type='password';on.classList.remove('hidden');off.classList.add('hidden')}})(this)"
                  aria-label="Toggle password visibility"
                >
                  <.icon name="eye" class="eye-on w-4 h-4" />
                  <.icon name="eye-slash" class="eye-off w-4 h-4 hidden" />
                </button>
              </div>
            </div>

            <input type="hidden" name="user[remember_me]" value="false" />

            <button
              type="submit"
              class="w-full h-10 rounded-md bg-gray-900 text-white text-sm font-medium hover:bg-gray-800 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-gray-900 focus-visible:ring-offset-2"
            >
              Log in
            </button>
          </.form>

          <p class="text-center text-sm text-gray-500">
            Don't have an account yet?
            <.link navigate={~p"/register"} class="font-semibold text-gray-900 hover:underline">
              Sign up
            </.link>
          </p>
        </div>
      </div>
    </div>
    """
  end

  def mount(_params, _session, socket) do
    email = live_flash(socket.assigns.flash, :email)
    form = to_form(%{"email" => email}, as: "user")
    {:ok, assign(socket, form: form), temporary_assigns: [form: form]}
  end
end
