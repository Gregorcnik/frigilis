from flask import (
	Blueprint, flash, g, redirect, render_template, request, url_for
)
from werkzeug.exceptions import abort

from .auth import login_required
from .db import get_db

bp = Blueprint('games', __name__)

@bp.route('/')
@login_required
def index():
	db = get_db()
	games = db.execute(
		'select game.name, country.lives as lives, country.action_points as ap from game'
		'join country on game.id=country.game_id'
		'join user on user.id=country.user_id'
		'where user.id = ?',
		(g.user['id'],)
	).fetchall()
	return render_template('overview.html', games=games)

def check_game_permissions(game_id):
	db = get_db()

	game_exists = db.execute(
		'select exists(select 1 from game where id = ?)',
		(game_id,)
	).fetchone()[0]
	if not game_exists:
		abort(404)

	players = db.execute(
		'select user.id from country'
		'join user on user.id=country.user_id'
		'where country.game_id = ?',
		(game_id,)
	).fetchall()
	if g.user['id'] not in players:
			abort(403)

@bp.route("/<int:game_id>")
@login_required
def game(game_id):
	check_game_permissions(game_id)
	db = get_db()

	countries = db.execute(
		'WITH current_user AS ('
		'    SELECT id FROM user WHERE id = ?'
		')'
		'SELECT'
		'    user.username AS name,'
		'    user.initials,'
		'    country.position_x AS x,'
		'    country.position_y AS y,'
		'    CASE WHEN country.user_id = current_user.id'
		'         THEN country.radius END AS radius,'
		'    CASE WHEN country.user_id = current_user.id'
		'         THEN country.action_points END AS ap,'
		'    CASE WHEN country.user_id = current_user.id'
		'         THEN country.lives END AS lives'
		'FROM country'
		'JOIN user ON user.id = country.user_id'
		'CROSS JOIN current_user'
		'WHERE country.game_id = ? AND country.lives > 0',
		(g.user["id"], game_id)
	)

	... # TODO the rest :)
