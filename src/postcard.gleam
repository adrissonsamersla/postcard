import dot_env as dot
import dot_env/env
import gleam/erlang/process
import gleam/io
import telega
import telega/reply
import telega/router
import telega/update
import telega_httpc

fn start_handler(ctx, command: update.Command) {
  use ctx <- telega.log_context(ctx, "start")

  let text =
    "🌍 Welcome to Postcard!\n\n"
    <> "Collect digital postcards from the places you visit.\n\n"
    <> "You currently own 0 postcards."

  let assert Ok(_) = reply.with_text(ctx, text)

  Ok(ctx)
}

fn help_handler(ctx, command: update.Command) {
  use ctx <- telega.log_context(ctx, "help")

  let assert Ok(_) =
    reply.with_text(ctx, "/start - Start the bot\n" <> "/help - Show help")

  Ok(ctx)
}

fn unknown_text_handler(ctx, text: String) {
  use ctx <- telega.log_context(ctx, "text")

  let assert Ok(_) =
    reply.with_text(ctx, "I don't understand yet 😅\n" <> "Try /start")

  Ok(ctx)
}

pub fn main() {
  // Load environment variables from .env file
  dot.new()
  |> dot.set_debug(True)
  |> dot.load

  // Get bot name and token from environment variables
  use bot_name <- env.get_then("BOT_NAME")
  use bot_token <- env.get_then("BOT_TOKEN")

  let router =
    router.new(bot_name)
    |> router.on_commands(["start"], start_handler)
    |> router.on_commands(["help"], help_handler)
    |> router.on_any_text(unknown_text_handler)

  let client = telega_httpc.new(bot_token)

  io.println("Starting bot")

  let assert Ok(_bot) =
    telega.new_for_polling(api_client: client)
    |> telega.with_router(router)
    |> telega.init_for_polling_nil_session()

  io.println("Bot initialized")

  Ok(process.sleep_forever())
}
