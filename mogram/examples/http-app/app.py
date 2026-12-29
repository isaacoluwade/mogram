"""A notes service: one route that saves a note."""


def create_note(db, text):
    db.execute("INSERT INTO notes (text) VALUES (?)", (text,))
    db.commit()
    return 201
