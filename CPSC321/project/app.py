"""Streamlit web app for the steam library value & backlog tracker.

Author: Greyson Knippel
Course: CPSC 321
Date: Fall 2026

Description: Step 3 implements UC7, the value report. The backlog manager
(UC2-UC5), catalog search (UC6), recommendations (UC8), and price history
(UC9) pages are added in step 4.

Usage:
  streamlit run app.py
"""

import psycopg as pg
import streamlit as st

import steam_ops as ops
from db_config import DB_CONFIG


def money(x) -> str:
    """formats a dollar amount, or a dash if there is none"""
    return '-' if x is None else f'${x:,.2f}'


def value_report_page(cn: pg.Connection, user_id: int) -> None:
    """displays the UC7 value report for the given user"""
    count, spent, hours, avg_cph = ops.library_summary(cn, user_id)
    c1, c2, c3, c4 = st.columns(4)
    c1.metric('Games owned', count)
    c2.metric('Total spent', money(spent))
    c3.metric('Total hours', f'{hours:,.1f}')
    c4.metric('Avg cost per hour', money(avg_cph))

    st.subheader('Value by genre')
    rows = ops.value_by_genre(cn, user_id)
    st.dataframe(
        [{'Genre': name, 'Games': n, 'Spent': money(s),
          'Hours': float(h), 'Cost per hour': money(cph)}
         for name, n, s, h, cph in rows],
        hide_index=True, width='stretch')

    st.subheader('Tags you tend to overpay for')
    left, right = st.columns(2)
    min_spent = left.number_input('Spent more than ($)', min_value=0.0,
                                  value=50.0, step=10.0)
    max_hours = right.number_input('Averaged fewer than (hours per game)',
                                   min_value=0.0, value=10.0, step=1.0)
    rows = ops.overpaid_tags(cn, user_id, min_spent, max_hours)
    if rows:
        st.dataframe(
            [{'Tag': name, 'Games': n, 'Spent': money(s),
              'Avg hours': float(h)}
             for name, n, s, h in rows],
            hide_index=True, width='stretch')
    else:
        st.info('No tags match these limits.')

    st.subheader('Regret games')
    st.caption(f'Games with a cost per hour above your average '
               f'({money(avg_cph)}). Never played games are listed first.')
    rows = ops.regret_games(cn, user_id)
    if rows:
        st.dataframe(
            [{'Game': title, 'Price paid': money(paid),
              'Hours': float(h),
              'Cost per hour': 'never played' if cph is None else money(cph)}
             for title, paid, h, cph in rows],
            hide_index=True, width='stretch')
    else:
        st.success('No regret games. Every purchase paid off!')


def main() -> None:
    st.set_page_config(page_title='Steam Value Tracker', page_icon='🎮')
    st.title('Steam Library Value & Backlog Tracker')
    with pg.connect(**DB_CONFIG) as cn:
        users = ops.list_users(cn)
        if not users:
            st.warning('No users found. Run schema.sql and sample_data.sql.')
            return
        names = {name: uid for uid, name in users}
        username = st.sidebar.selectbox('User', list(names))
        st.sidebar.radio('Page', ['Value report'])
        st.header(f'Value report for {username}')
        value_report_page(cn, names[username])


if __name__ == '__main__':
    main()
