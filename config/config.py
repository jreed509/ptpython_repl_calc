
import math
import numpy as np
import pint

__all__ = ["configure"]

# Automatic bracket and quote pairs
PAIRS = {
    "(": ")",
    "[": "]",
    "{": "}",
    '"': '"',
    "'": "'",
}


def on_startup(cli):
    """Clear the terminal when ptpython starts."""
    cli.renderer.clear()


def configure(repl):
    """Configure ptpython as an engineering calculator."""

    # --- STARTUP ---

    repl.on_startup = on_startup

    # Pint unit registry
    u = pint.UnitRegistry(auto_reduce_dimensions=True)
    Q_ = u.Quantity

    # Compact Pint quantity output
    def pretty_repr(self):
        return format(self, "~P")

    Q_.__repr__ = pretty_repr

    # Unit conversion helpers
    def to(quantity, units):
        return quantity.to(units)

    def mag(quantity):
        return quantity.magnitude

    # Expose calculator libraries and helpers in the REPL
    g = repl.get_globals()
    g.update({
        "math": math,
        "np": np,
        "pint": pint,
        "u": u,
        "Q_": Q_,
        "to": to,
        "mag": mag,
    })

    # --- SETTINGS ---

    repl.highlight_matching_parenthesis = True
    repl.paste_mode = False
    repl.insert_blank_line_after_output = False
    repl.insert_blank_line_after_input = False
    repl.show_docstring = True
    repl.enable_mouse_support = True
    repl.use_code_colorscheme("native")

    # Beam cursor
    repl.cursor_shape_config = "Beam"

    # --- AUTOMATIC BRACKETS AND QUOTES ---

    @repl.add_key_binding("(")
    @repl.add_key_binding("[")
    @repl.add_key_binding("{")
    @repl.add_key_binding('"')
    @repl.add_key_binding("'")
    def auto_close(event):
        """Wrap selection or insert matching brackets/quotes."""
        buf = event.app.current_buffer
        opening = event.key_sequence[0].key
        closing = PAIRS[opening]

        # Wrap selected text, replacing the original selection
        if buf.selection_state is not None:
            selected = buf.cut_selection()
            buf.insert_text(opening + selected.text + closing)
            return

        doc = buf.document
        next_char = doc.current_char

        # Quote handling
        if opening in ('"', "'"):
            # Skip an existing closing quote
            if next_char == opening:
                buf.cursor_right()
                return

            # Avoid auto-pairing immediately before identifiers
            if next_char and (next_char.isalnum() or next_char == "_"):
                buf.insert_text(opening)
                return

        # Avoid auto-pairing brackets before identifiers
        if opening in "([{" and next_char and next_char.isalnum():
            buf.insert_text(opening)
            return

        buf.insert_text(opening + closing)
        buf.cursor_left()

    # --- SKIP EXISTING CLOSING BRACKETS ---

    @repl.add_key_binding(")")
    @repl.add_key_binding("]")
    @repl.add_key_binding("}")
    def skip_closing(event):
        """Skip an existing closing bracket instead of duplicating it."""
        buf = event.app.current_buffer
        char = event.key_sequence[0].key

        if buf.document.current_char == char:
            buf.cursor_right()
        else:
            buf.insert_text(char)

    # --- CALCULATOR OPERATOR SHORTCUTS ---

    # Reference previous result when starting
    # an expression with an arithmetic operator.
    for op in "+*/%":

        @repl.add_key_binding(op)
        def insert_operator(event, op=op):
            buf = event.app.current_buffer

            if not buf.text:
                buf.insert_text("_")

            buf.insert_text(op)

    # Automatically prepend "_" when typing ".to"
    # at the beginning of an expression.
    @repl.add_key_binding("o")
    def insert_o(event):
        buf = event.app.current_buffer

        if buf.text == ".t" and buf.cursor_position == 2:
            buf.insert_text("o")
            buf.cursor_position = 0
            buf.insert_text("_")
            buf.cursor_position = len(buf.text)
        else:
            buf.insert_text("o")

    # --- SMART MINUS SHORTCUT ---

    # Minus starts as a normal negative sign.
    @repl.add_key_binding("-")
    def insert_minus(event):
        event.app.current_buffer.insert_text("-")

    # Typing "- " at the beginning of an expression
    # automatically changes it to "_- ".
    @repl.add_key_binding(" ")
    def insert_space(event):
        buf = event.app.current_buffer

        if buf.text == "-" and buf.cursor_position == 1:
            buf.insert_text(" ")
            buf.cursor_position = 0
            buf.insert_text("_")
            buf.cursor_position = len(buf.text)
        else:
            buf.insert_text(" ")
