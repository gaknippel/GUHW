"""Database functions for the steam library value & backlog tracker.

Author: Greyson Knippel
Course: CPSC 321
Date: Fall 2026

Description: The following functions execute various SQL statements over
the tracker tables using the given connection. Cost per hour is price paid
divided by hours played. A user's average cost per hour is their total
amount spent divided by their total hours, so long games are not ignored.
"""

import psycopg as pg


def list_users(cn: pg.Connection) -> list[tuple]:
    """returns the id and username of every user, sorted by username"""
    q = """
        SELECT user_id, username
          FROM app_user
         ORDER BY username;
    """
    with cn.cursor() as cur:
        cur.execute(q)
        return cur.fetchall()


def library_summary(cn: pg.Connection, user_id: int) -> tuple:
    """returns the number of games, total spent, total hours, and average
    cost per hour of the given user's library. the average is none if the
    user has no hours played
    """
    q = """
        SELECT COUNT(*), COALESCE(SUM(price_paid), 0),
               COALESCE(SUM(hours_played), 0),
               ROUND(SUM(price_paid) / NULLIF(SUM(hours_played), 0), 2)
          FROM purchase
         WHERE user_id = %s;
    """
    with cn.cursor() as cur:
        cur.execute(q, (user_id,))
        return cur.fetchone()


def value_by_genre(cn: pg.Connection, user_id: int) -> list[tuple]:
    """UC7 question kind (1): returns the genre, number of games, total
    spent, total hours, and average cost per hour for each genre in the
    given user's library, worst value first. genres with no hours played
    have a cost per hour of none and are listed first
    """
    q = """
        SELECT gn.name, COUNT(*), SUM(p.price_paid), SUM(p.hours_played),
               ROUND(SUM(p.price_paid) / NULLIF(SUM(p.hours_played), 0), 2)
                   AS cost_per_hour
          FROM purchase p
               JOIN game_genre gg ON gg.app_id = p.app_id
               JOIN genre gn ON gn.genre_id = gg.genre_id
         WHERE p.user_id = %s
         GROUP BY gn.genre_id, gn.name
         ORDER BY cost_per_hour DESC NULLS FIRST, gn.name;
    """
    with cn.cursor() as cur:
        cur.execute(q, (user_id,))
        return cur.fetchall()


def overpaid_tags(cn: pg.Connection, user_id: int, min_spent: float,
                  max_avg_hours: float) -> list[tuple]:
    """UC7 question kind (2): returns the tag, number of games, total
    spent, and average hours per game for each tag where the given user
    spent more than min_spent but averaged fewer than max_avg_hours hours
    per game, most spent first
    """
    q = """
        SELECT t.name, COUNT(*), SUM(p.price_paid),
               ROUND(AVG(p.hours_played), 1)
          FROM purchase p
               JOIN game_tag gt ON gt.app_id = p.app_id
               JOIN tag t ON t.tag_id = gt.tag_id
         WHERE p.user_id = %s
         GROUP BY t.tag_id, t.name
        HAVING SUM(p.price_paid) > %s AND AVG(p.hours_played) < %s
         ORDER BY SUM(p.price_paid) DESC, t.name;
    """
    with cn.cursor() as cur:
        cur.execute(q, (user_id, min_spent, max_avg_hours))
        return cur.fetchall()


def regret_games(cn: pg.Connection, user_id: int) -> list[tuple]:
    """UC7 question kind (3): returns the title, price paid, hours played,
    and cost per hour of each game the given user paid for whose cost per
    hour is above the user's average. games never played have a cost per
    hour of none and are listed first
    """
    q = """
        SELECT g.title, p.price_paid, p.hours_played,
               ROUND(p.price_paid / NULLIF(p.hours_played, 0), 2)
                   AS cost_per_hour
          FROM purchase p
               JOIN game g ON g.app_id = p.app_id
         WHERE p.user_id = %s
           AND p.price_paid > 0
           AND (p.hours_played = 0
                OR p.price_paid / NULLIF(p.hours_played, 0) >
                   (SELECT SUM(p2.price_paid) / NULLIF(SUM(p2.hours_played), 0)
                      FROM purchase p2
                     WHERE p2.user_id = p.user_id))
         ORDER BY cost_per_hour DESC NULLS FIRST, g.title;
    """
    with cn.cursor() as cur:
        cur.execute(q, (user_id,))
        return cur.fetchall()
