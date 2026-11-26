DROP TABLE IF EXISTS user;
DROP TABLE IF EXISTS game;
DROP TABLE IF EXISTS country;
DROP TABLE IF EXISTS action;

CREATE TABLE user (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	username TEXT UNIQUE NOT NULL,
	password TEXT NOT NULL,
	initials TEXT NOT NULL
		CHECK(length(initials) = 2)
		CHECK(initials GLOB '[A-Z][A-Z]')
);

CREATE TABLE game (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	game_start DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	game_owner INTEGER NOT NULL,

	FOREIGN KEY (game_owner) REFERENCES user(id)
);

CREATE TABLE country (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	user_id INTEGER NOT NULL,
	game_id INTEGER NOT NULL,

	lives INTEGER NOT NULL DEFAULT 3,
	action_points INTEGER NOT NULL DEFAULT 1,
	radius INTEGER NOT NULL,
	position_x INTEGER NOT NULL,
	position_y INTEGER NOT NULL,

	FOREIGN KEY (user_id) REFERENCES user(id),
	FOREIGN KEY (game_id) REFERENCES game(id),

	UNIQUE(user_id, game_id),

	CHECK (
        (lives != 0
            AND action_points IS NOT NULL
            AND radius IS NOT NULL
            AND position_x IS NOT NULL
            AND position_y IS NOT NULL)
        OR
        (lives = 0
            AND action_points IS NULL
            AND radius IS NULL
            AND position_x IS NULL
            AND position_y IS NULL)
    )
);

CREATE TABLE action (
	id INTEGER PRIMARY KEY AUTOINCREMENT,
	game_id INTEGER NOT NULL,
	country_id INTEGER NOT NULL,
	time_played DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
	move_type TEXT NOT NULL
		CHECK(move_type IN ('attack', 'move', 'gift', 'expand')),
	destination_x INTEGER,
	destination_y INTEGER,

	FOREIGN KEY (game_id) REFERENCES game(id),
	FOREIGN KEY (country_id) REFERENCES country(id)
);
