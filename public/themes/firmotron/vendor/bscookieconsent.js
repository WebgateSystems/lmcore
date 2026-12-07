var popupHtml = `
        <div id="bscookieconsent_injected" tabindex="0" role="alert" aria-live="assertive" data-nosnippet="" class=""
            style="display: none;">
            <div class="bscookieconsent_pre_header">
                <div class="bscookieconsent_small_language_drop_down">
                    <div class="bscookieconsent_custom_select" data-cs-custom-select="select">
                        <!-- <div class="bscookieconsent_custom_select_selected" data-cs-custom-select="selected"
                            data-type="small">
                            <div class="bscookieconsent_custom_select_globe">
                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20">
                                    <defs>
                                        <style>
                                            .bscookieconsent_globe {
                                                fill: #1c1c1c;
                                            }
                                        </style>
                                    </defs>
                                    <g id="cs-lang" data-name="Cs Lang">
                                        <g id="cs-lang-1" data-name="Cs Lang 1">
                                            <path class="bscookieconsent_globe"
                                                d="M10,0A10,10,0,1,0,20,10,10,10,0,0,0,10,0Zm6.9,6H14a17.83,17.83,0,0,0-1.4-3.6A8,8,0,0,1,16.9,6ZM10,2a13.43,13.43,0,0,1,1.9,4H8.1A14.7,14.7,0,0,1,10,2ZM2.3,12A6.45,6.45,0,0,1,2,10a6.45,6.45,0,0,1,.3-2H5.7a13.4,13.4,0,0,0-.1,2c0,.7.1,1.3.1,2Zm.8,2h3a15.81,15.81,0,0,0,1.4,3.6A7.92,7.92,0,0,1,3.1,14ZM6,6H3A8.43,8.43,0,0,1,7.3,2.4C6.8,3.6,6.4,4.8,6,6Zm4,12a13.43,13.43,0,0,1-1.9-4h3.8A14.7,14.7,0,0,1,10,18Zm2.3-6H7.7a13.55,13.55,0,0,1-.2-2,12.31,12.31,0,0,1,.2-2h4.7a12.31,12.31,0,0,1,.2,2A13.8,13.8,0,0,1,12.3,12Zm.3,5.6A14.19,14.19,0,0,0,14,14h2.9A8.5,8.5,0,0,1,12.6,17.6ZM14.4,12a13.4,13.4,0,0,0,.1-2c0-.7-.1-1.3-.1-2h3.4a6.45,6.45,0,0,1,.3,2,6.45,6.45,0,0,1-.3,2Z">
                                            </path>
                                        </g>
                                    </g>
                                </svg>
                            </div>
                        </div> -->
                        <div class="bscookieconsent_custom_select_items">
                            <div class="bscookieconsent_custom_select_item" data-code="def_cookie_lang"
                                data-value="English" data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPkdCPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMEExN0E3IiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiMwMzBFODgiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0U2MjczRSIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjQ0YxNTJCIiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgPC9kZWZzPgogICAgPGcgaWQ9IlN5bWJvbHMiIHN0cm9rZT0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxIiBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPgogICAgICAgIDxnIGlkPSJHQiI+CiAgICAgICAgICAgIDxyZWN0IGlkPSJGbGFnQmFja2dyb3VuZCIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJNYXNrLUNvcHkiIGZpbGw9InVybCgjbGluZWFyR3JhZGllbnQtMikiIHg9Ii0wLjAwMTg4NzMyMTQ3IiB5PSIwIiB3aWR0aD0iMjEiIGhlaWdodD0iMTUiPjwvcmVjdD4KICAgICAgICAgICAgPHBhdGggZD0iTTUuMDAzNDE4NjEsMTAgTC0wLjAwMTg4NzMyMTQ3LDEwIEwtMC4wMDE4ODczMjE0Nyw1IEw1LjAwMzQxODYxLDUgTC0yLjA4MjEyNTAzLDAuMjIwNzQwNDcyIEwtMC45NjM3MzkyMiwtMS40MzczMzQ2NyBMNy45OTgxMTI2OCw0LjYwNzUxMDc2IEw3Ljk5ODExMjY4LC0xIEwxMi45OTgxMTI3LC0xIEwxMi45OTgxMTI3LDQuNjA3NTEwNzYgTDIxLjk1OTk2NDYsLTEuNDM3MzM0NjcgTDIzLjA3ODM1MDQsMC4yMjA3NDA0NzIgTDE1Ljk5MjgwNjcsNSBMMjAuOTk4MTEyNyw1IEwyMC45OTgxMTI3LDEwIEwxNS45OTI4MDY3LDEwIEwyMy4wNzgzNTA0LDE0Ljc3OTI1OTUgTDIxLjk1OTk2NDYsMTYuNDM3MzM0NyBMMTIuOTk4MTEyNywxMC4zOTI0ODkyIEwxMi45OTgxMTI3LDE2IEw3Ljk5ODExMjY4LDE2IEw3Ljk5ODExMjY4LDEwLjM5MjQ4OTIgTC0wLjk2MzczOTIyLDE2LjQzNzMzNDcgTC0yLjA4MjEyNTAzLDE0Ljc3OTI1OTUgTDUuMDAzNDE4NjEsMTAgWiIgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTEpIj48L3BhdGg+CiAgICAgICAgICAgIDxwYXRoIGQ9Ik0xNC4xMzY0OTAxLDQuOTU4MDAxOTIgTDIzLjYzNTUxMzYsLTEuMjkxMTQzNTkgQzIzLjc1MDg2MTgsLTEuMzY3MDI4IDIzLjc4Mjg1MzUsLTEuNTIyMDUyNjYgMjMuNzA2OTY5MSwtMS42Mzc0MDA4NyBDMjMuNjMxMDg0NywtMS43NTI3NDkwOCAyMy40NzYwNiwtMS43ODQ3NDA4MiAyMy4zNjA3MTE4LC0xLjcwODg1NjQxIEwxMy44NjE2ODg0LDQuNTQwMjg5MSBDMTMuNzQ2MzQwMiw0LjYxNjE3MzUgMTMuNzE0MzQ4NCw0Ljc3MTE5ODE3IDEzLjc5MDIzMjgsNC44ODY1NDYzOCBDMTMuODY2MTE3Miw1LjAwMTg5NDU5IDE0LjAyMTE0MTksNS4wMzM4ODYzMiAxNC4xMzY0OTAxLDQuOTU4MDAxOTIgWiIgaWQ9IkxpbmUiIGZpbGw9IiNEQjFGMzUiIGZpbGwtcnVsZT0ibm9uemVybyI+PC9wYXRoPgogICAgICAgICAgICA8cGF0aCBkPSJNMTQuODY3OTY1MSwxMC40ODA0Mzc3IEwyMy4zODMzNDYsMTYuMjIwMDYxNyBDMjMuNDk3ODM3NiwxNi4yOTcyMzI1IDIzLjY1MzIxMDYsMTYuMjY2OTc4IDIzLjczMDM4MTQsMTYuMTUyNDg2NCBDMjMuODA3NTUyMiwxNi4wMzc5OTQ4IDIzLjc3NzI5NzcsMTUuODgyNjIxOCAyMy42NjI4MDYxLDE1LjgwNTQ1MSBMMTUuMTQ3NDI1MywxMC4wNjU4MjcgQzE1LjAzMjkzMzcsOS45ODg2NTYxOSAxNC44Nzc1NjA2LDEwLjAxODkxMDcgMTQuODAwMzg5OCwxMC4xMzM0MDIzIEMxNC43MjMyMTkxLDEwLjI0Nzg5MzggMTQuNzUzNDczNSwxMC40MDMyNjY5IDE0Ljg2Nzk2NTEsMTAuNDgwNDM3NyBaIiBpZD0iTGluZS1Db3B5LTIiIGZpbGw9IiNEQjFGMzUiIGZpbGwtcnVsZT0ibm9uemVybyI+PC9wYXRoPgogICAgICAgICAgICA8cGF0aCBkPSJNNi4xNDE5Nzk4Miw0LjUyNTUzNDggTC0yLjc0MDI4MzM2LC0xLjQ2MDU0OTE5IEMtMi44NTQ3Nzk5LC0xLjUzNzcxMjYyIC0zLjAxMDE1MTAxLC0xLjUwNzQ0ODE2IC0zLjA4NzMxNDQ0LC0xLjM5Mjk1MTYxIEMtMy4xNjQ0Nzc4NywtMS4yNzg0NTUwNyAtMy4xMzQyMTM0MSwtMS4xMjMwODM5NyAtMy4wMTk3MTY4NywtMS4wNDU5MjA1NCBMNS44NjI1NDYzMiw0Ljk0MDE2MzQ1IEM1Ljk3NzA0Mjg2LDUuMDE3MzI2ODggNi4xMzI0MTM5Niw0Ljk4NzA2MjQxIDYuMjA5NTc3MzksNC44NzI1NjU4NyBDNi4yODY3NDA4Myw0Ljc1ODA2OTMzIDYuMjU2NDc2MzYsNC42MDI2OTgyMyA2LjE0MTk3OTgyLDQuNTI1NTM0OCBaIiBpZD0iTGluZS1Db3B5IiBmaWxsPSIjREIxRjM1IiBmaWxsLXJ1bGU9Im5vbnplcm8iPjwvcGF0aD4KICAgICAgICAgICAgPHBhdGggZD0iTTYuODI3NDc0MDQsOS45OTUzMjQ1NiBMLTMuMDE4MTY4MDUsMTYuNTI0NDk5NCBDLTMuMTMzMjM2NDQsMTYuNjAwODA3NCAtMy4xNjQ2NTc5MiwxNi43NTU5NDg3IC0zLjA4ODM0OTg3LDE2Ljg3MTAxNzEgQy0zLjAxMjA0MTgzLDE2Ljk4NjA4NTQgLTIuODU2OTAwNTgsMTcuMDE3NTA2OSAtMi43NDE4MzIxOCwxNi45NDExOTg5IEw3LjEwMzgwOTkxLDEwLjQxMjAyNDEgQzcuMjE4ODc4MywxMC4zMzU3MTYgNy4yNTAyOTk3OCwxMC4xODA1NzQ4IDcuMTczOTkxNzQsMTAuMDY1NTA2NCBDNy4wOTc2ODM2OSw5Ljk1MDQzNzk5IDYuOTQyNTQyNDQsOS45MTkwMTY1MSA2LjgyNzQ3NDA0LDkuOTk1MzI0NTYgWiIgaWQ9IkxpbmUtQ29weS0zIiBmaWxsPSIjREIxRjM1IiBmaWxsLXJ1bGU9Im5vbnplcm8iPjwvcGF0aD4KICAgICAgICAgICAgPHBvbHlnb24gaWQ9IlJlY3RhbmdsZS0yLUNvcHktMyIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0zKSIgcG9pbnRzPSItMC4wMDE4ODczMjE0NyA5IDguOTk4MTEyNjggOSA4Ljk5ODExMjY4IDE1IDExLjk5ODExMjcgMTUgMTEuOTk4MTEyNyA5IDIwLjk5ODExMjcgOSAyMC45OTgxMTI3IDYgMTEuOTk4MTEyNyA2IDExLjk5ODExMjcgMCA4Ljk5ODExMjY4IDAgOC45OTgxMTI2OCA2IC0wLjAwMTg4NzMyMTQ3IDYiPjwvcG9seWdvbj4KICAgICAgICA8L2c+CiAgICA8L2c+Cjwvc3ZnPg=="
                                        alt="English" data-cs-custom-select="item-flag">
                                </div>
                                <span>English</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="de" data-value="German"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPkRFPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMjYyNjI2IiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiMwRDBEMEQiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwMTUxNSIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjREUwMDAwIiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtNCI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkQ1MjEiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0ZGQ0YwMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgIDwvZGVmcz4KICAgIDxnIGlkPSJTeW1ib2xzIiBzdHJva2U9Im5vbmUiIHN0cm9rZS13aWR0aD0iMSIgZmlsbD0ibm9uZSIgZmlsbC1ydWxlPSJldmVub2RkIj4KICAgICAgICA8ZyBpZD0iREUiPgogICAgICAgICAgICA8cmVjdCBpZD0iRmxhZ0JhY2tncm91bmQiIGZpbGw9InVybCgjbGluZWFyR3JhZGllbnQtMSkiIHg9IjAiIHk9IjAiIHdpZHRoPSIyMSIgaGVpZ2h0PSIxNSI+PC9yZWN0PgogICAgICAgICAgICA8cmVjdCBpZD0iUmVjdGFuZ2xlLTIiIGZpbGw9InVybCgjbGluZWFyR3JhZGllbnQtMikiIHg9IjAiIHk9IjAiIHdpZHRoPSIyMSIgaGVpZ2h0PSI1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMiIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0zKSIgeD0iMCIgeT0iNSIgd2lkdGg9IjIxIiBoZWlnaHQ9IjUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTQpIiB4PSIwIiB5PSIxMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjUiPjwvcmVjdD4KICAgICAgICA8L2c+CiAgICA8L2c+Cjwvc3ZnPg=="
                                        alt="German" data-cs-custom-select="item-flag">
                                </div>
                                <span>German</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="fr" data-value="French"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPkZSPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjRjQ0NjUzIiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNFRTJBMzkiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iIzEwMzVCQiIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMDQyMzk2IiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgPC9kZWZzPgogICAgPGcgaWQ9IlN5bWJvbHMiIHN0cm9rZT0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxIiBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPgogICAgICAgIDxnIGlkPSJGUiI+CiAgICAgICAgICAgIDxyZWN0IGlkPSJGbGFnQmFja2dyb3VuZCIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJNYXNrIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTIpIiB4PSIxMCIgeT0iMCIgd2lkdGg9IjExIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMiIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0zKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjciIGhlaWdodD0iMTUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yLUNvcHkiIGZpbGw9InVybCgjbGluZWFyR3JhZGllbnQtMSkiIHg9IjciIHk9IjAiIHdpZHRoPSI3IiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgPC9nPgogICAgPC9nPgo8L3N2Zz4="
                                        alt="French" data-cs-custom-select="item-flag">
                                </div>
                                <span>French</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="it" data-value="Italian"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPklUPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjRTQzRDRDIiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNDQzJFM0MiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iIzFCQjY1RCIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMTM5MTQ5IiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgPC9kZWZzPgogICAgPGcgaWQ9IlN5bWJvbHMiIHN0cm9rZT0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxIiBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPgogICAgICAgIDxnIGlkPSJJVCI+CiAgICAgICAgICAgIDxyZWN0IGlkPSJGbGFnQmFja2dyb3VuZCIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJNYXNrIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTIpIiB4PSIxMCIgeT0iMCIgd2lkdGg9IjExIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMiIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0zKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjciIGhlaWdodD0iMTUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yLUNvcHkiIGZpbGw9InVybCgjbGluZWFyR3JhZGllbnQtMSkiIHg9IjciIHk9IjAiIHdpZHRoPSI3IiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgPC9nPgogICAgPC9nPgo8L3N2Zz4="
                                        alt="Italian" data-cs-custom-select="item-flag">
                                </div>
                                <span>Italian</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="es" data-value="Spanish"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPkVTPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjREQxNzJDIiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNDNjBCMUYiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0ZGRDEzMyIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjRkZDNTAwIiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgPC9kZWZzPgogICAgPGcgaWQ9IlN5bWJvbHMiIHN0cm9rZT0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxIiBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPgogICAgICAgIDxnIGlkPSJFUyI+CiAgICAgICAgICAgIDxyZWN0IGlkPSJGbGFnQmFja2dyb3VuZCIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMiIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0yKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjQiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTIpIiB4PSIwIiB5PSIxMSIgd2lkdGg9IjIxIiBoZWlnaHQ9IjQiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTMpIiB4PSIwIiB5PSI0IiB3aWR0aD0iMjEiIGhlaWdodD0iNyI+PC9yZWN0PgogICAgICAgICAgICA8cG9seWdvbiBpZD0iUmVjdGFuZ2xlLTEzOS1Db3B5IiBmaWxsPSIjRkZFREIxIiBwb2ludHM9IjUuNSA3IDYuNSA3IDYuNSA3LjUgNS41IDcuNSI+PC9wb2x5Z29uPgogICAgICAgICAgICA8cGF0aCBkPSJNNC45MTUwMjY1LDguNDU5NTIwNyBDNC45Mzk2NTA2NSw4Ljc1NTAxMDUgNS4yMDYwOTIzLDkgNS41LDkgQzUuNzk0MjUxNjQsOSA2LjA2MDQ0MDIzLDguNzUzOTE5OTQgNi4wODQ5NzM1LDguNDU5NTIwNyBMNi4yMDY2MDAyMyw3IEw0Ljc5MzM5OTc3LDcgTDQuOTE1MDI2NSw4LjQ1OTUyMDcgWiBNNC4yOTEyODI0Miw2Ljk5NTM4ODk4IEM0LjI2ODQ4Mjc3LDYuNzIxNzkzMiA0LjQ4MDcxMjg5LDYuNSA0Ljc1NTkxMjMsNi41IEw2LjI0NDA4NzcsNi41IEM2LjUyMzQ5NTM1LDYuNSA2LjczMjAyMDYyLDYuNzE1NzUyNiA2LjcwODcxNzU4LDYuOTk1Mzg4OTggTDYuNTgzMjQ2MzgsOC41MDEwNDM0NCBDNi41MzcyNzA2Nyw5LjA1Mjc1MTkxIDYuMDU2MTM1MTgsOS41IDUuNSw5LjUgQzQuOTQ3NzE1MjUsOS41IDQuNDYzMTExNjQsOS4wNTczMzk2NyA0LjQxNjc1MzYyLDguNTAxMDQzNDQgTDQuMjkxMjgyNDIsNi45OTUzODg5OCBaIiBpZD0iUmVjdGFuZ2xlLTEzNyIgZmlsbD0iI0E0MTUxNyIgZmlsbC1ydWxlPSJub256ZXJvIj48L3BhdGg+CiAgICAgICAgICAgIDxwb2x5Z29uIGlkPSJSZWN0YW5nbGUtMTM5IiBmaWxsPSIjQTQxNTE3IiBwb2ludHM9IjQuNSA3LjUgNi41IDcuNSA2LjUgOCA2IDggNS41IDkgNSA4IDQuNSA4Ij48L3BvbHlnb24+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMTM1IiBmaWxsPSIjQTQxNTE3IiB4PSIzIiB5PSI2IiB3aWR0aD0iMSIgaGVpZ2h0PSIzLjUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0xMzUtQ29weSIgZmlsbD0iI0E0MTUxNyIgeD0iNyIgeT0iNiIgd2lkdGg9IjEiIGhlaWdodD0iMy41Ij48L3JlY3Q+CiAgICAgICAgICAgIDxwYXRoIGQ9Ik00LjUsNS41IEM0LjUsNS4yMjM4NTc2MyA0LjcxNDAzNTAzLDUgNS4wMDQ2ODQ0NSw1IEw1Ljk5NTMxNTU1LDUgQzYuMjc0MDQ1MDgsNSA2LjUsNS4yMzE5MzM1OSA2LjUsNS41IEw2LjUsNS43NDc2NTc3OCBDNi41LDUuODg3MDIyNTQgNi4zOTI0NzEzMSw2IDYuMjU0NzYwNzQsNiBMNC43NDUyMzkyNiw2IEM0LjYwOTc5NzM2LDYgNC41LDUuODkyOTgyNDggNC41LDUuNzQ3NjU3NzggTDQuNSw1LjUgWiIgaWQ9IlJlY3RhbmdsZS0xMzgiIGZpbGw9IiNBNDE1MTciPjwvcGF0aD4KICAgICAgICA8L2c+CiAgICA8L2c+Cjwvc3ZnPg=="
                                        alt="Spanish" data-cs-custom-select="item-flag">
                                </div>
                                <span>Spanish</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="nl" data-value="Dutch"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPk5MPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjQ0EyQjM5IiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNBQzFGMkMiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iIzJDNTZBMiIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMjQ0ODg5IiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgPC9kZWZzPgogICAgPGcgaWQ9IlN5bWJvbHMiIHN0cm9rZT0ibm9uZSIgc3Ryb2tlLXdpZHRoPSIxIiBmaWxsPSJub25lIiBmaWxsLXJ1bGU9ImV2ZW5vZGQiPgogICAgICAgIDxnIGlkPSJOTCI+CiAgICAgICAgICAgIDxyZWN0IGlkPSJGbGFnQmFja2dyb3VuZCIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMiIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0yKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTMpIiB4PSIwIiB5PSIxMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9IlJlY3RhbmdsZS0yIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTEpIiB4PSIwIiB5PSI1IiB3aWR0aD0iMjEiIGhlaWdodD0iNSI+PC9yZWN0PgogICAgICAgIDwvZz4KICAgIDwvZz4KPC9zdmc+"
                                        alt="Dutch" data-cs-custom-select="item-flag">
                                </div>
                                <span>Dutch</span>
                            </div>
                            <div class="bscookieconsent_custom_select_item" data-code="pt" data-value="Portuguese"
                                data-cs-custom-select="item">
                                <div class="bscookieconsent_custom_select_flag">
                                    <img src="data:image/svg+xml;base64,PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPHN2ZyB3aWR0aD0iMjFweCIgaGVpZ2h0PSIxNXB4IiB2aWV3Qm94PSIwIDAgMjEgMTUiIHZlcnNpb249IjEuMSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIiB4bWxuczp4bGluaz0iaHR0cDovL3d3dy53My5vcmcvMTk5OS94bGluayI+CiAgICA8IS0tIEdlbmVyYXRvcjogc2tldGNodG9vbCA0NiAoNDQ0MjMpIC0gaHR0cDovL3d3dy5ib2hlbWlhbmNvZGluZy5jb20vc2tldGNoIC0tPgogICAgPHRpdGxlPlBUPC90aXRsZT4KICAgIDxkZXNjPkNyZWF0ZWQgd2l0aCBza2V0Y2h0b29sLjwvZGVzYz4KICAgIDxkZWZzPgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtMSI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRkZGRkYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0YwRjBGMCIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTIiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjRkYyOTM2IiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGRDBEMUIiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICAgICAgPGxpbmVhckdyYWRpZW50IHgxPSI1MCUiIHkxPSIwJSIgeDI9IjUwJSIgeTI9IjEwMCUiIGlkPSJsaW5lYXJHcmFkaWVudC0zIj4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iIzEyODQxNSIgb2Zmc2V0PSIwJSI+PC9zdG9wPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMEE2NTBDIiBvZmZzZXQ9IjEwMCUiPjwvc3RvcD4KICAgICAgICA8L2xpbmVhckdyYWRpZW50PgogICAgICAgIDxsaW5lYXJHcmFkaWVudCB4MT0iNTAlIiB5MT0iMCUiIHgyPSI1MCUiIHkyPSIxMDAlIiBpZD0ibGluZWFyR3JhZGllbnQtNCI+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiNGQUY5NEYiIG9mZnNldD0iMCUiPjwvc3RvcD4KICAgICAgICAgICAgPHN0b3Agc3RvcC1jb2xvcj0iI0Y4RjczNiIgb2Zmc2V0PSIxMDAlIj48L3N0b3A+CiAgICAgICAgPC9saW5lYXJHcmFkaWVudD4KICAgICAgICA8bGluZWFyR3JhZGllbnQgeDE9IjUwJSIgeTE9IjAlIiB4Mj0iNTAlIiB5Mj0iMTAwJSIgaWQ9ImxpbmVhckdyYWRpZW50LTUiPgogICAgICAgICAgICA8c3RvcCBzdG9wLWNvbG9yPSIjMUQ1MEI1IiBvZmZzZXQ9IjAlIj48L3N0b3A+CiAgICAgICAgICAgIDxzdG9wIHN0b3AtY29sb3I9IiMxNTQzOUQiIG9mZnNldD0iMTAwJSI+PC9zdG9wPgogICAgICAgIDwvbGluZWFyR3JhZGllbnQ+CiAgICA8L2RlZnM+CiAgICA8ZyBpZD0iU3ltYm9scyIgc3Ryb2tlPSJub25lIiBzdHJva2Utd2lkdGg9IjEiIGZpbGw9Im5vbmUiIGZpbGwtcnVsZT0iZXZlbm9kZCI+CiAgICAgICAgPGcgaWQ9IlBUIj4KICAgICAgICAgICAgPHJlY3QgaWQ9IkZsYWdCYWNrZ3JvdW5kIiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTEpIiB4PSIwIiB5PSIwIiB3aWR0aD0iMjEiIGhlaWdodD0iMTUiPjwvcmVjdD4KICAgICAgICAgICAgPHJlY3QgaWQ9Ik1hc2stQ29weSIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0yKSIgeD0iMCIgeT0iMCIgd2lkdGg9IjIxIiBoZWlnaHQ9IjE1Ij48L3JlY3Q+CiAgICAgICAgICAgIDxyZWN0IGlkPSJSZWN0YW5nbGUtMi1Db3B5IiBmaWxsPSJ1cmwoI2xpbmVhckdyYWRpZW50LTMpIiB4PSIwIiB5PSIwIiB3aWR0aD0iOCIgaGVpZ2h0PSIxNSI+PC9yZWN0PgogICAgICAgICAgICA8cGF0aCBkPSJNOCw5LjUgQzkuMTA0NTY5NSw5LjUgMTAsOC42MDQ1Njk1IDEwLDcuNSBDMTAsNi4zOTU0MzA1IDkuMTA0NTY5NSw1LjUgOCw1LjUgQzYuODk1NDMwNSw1LjUgNiw2LjM5NTQzMDUgNiw3LjUgQzYsOC42MDQ1Njk1IDYuODk1NDMwNSw5LjUgOCw5LjUgWiBNOCwxMC41IEM2LjM0MzE0NTc1LDEwLjUgNSw5LjE1Njg1NDI1IDUsNy41IEM1LDUuODQzMTQ1NzUgNi4zNDMxNDU3NSw0LjUgOCw0LjUgQzkuNjU2ODU0MjUsNC41IDExLDUuODQzMTQ1NzUgMTEsNy41IEMxMSw5LjE1Njg1NDI1IDkuNjU2ODU0MjUsMTAuNSA4LDEwLjUgWiIgaWQ9Ik92YWwtMSIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC00KSIgZmlsbC1ydWxlPSJub256ZXJvIj48L3BhdGg+CiAgICAgICAgICAgIDxwYXRoIGQ9Ik03LDYuMjU1Nzc4MzEgQzcsNi4xMTQ1MTU4NSA3LjEwNzUyODY5LDYgNy4yNDUyMzkyNiw2IEw4Ljc1NDc2MDc0LDYgQzguODkwMjAyNjQsNiA5LDYuMTEzOTQwMjQgOSw2LjI1NTc3ODMxIEw5LDguMDAxMDQzNDQgQzksOC41NTI3NTE5MSA4LjU1NjEzNTE4LDkgOCw5IEM3LjQ0NzcxNTI1LDkgNyw4LjU1NzMzOTY3IDcsOC4wMDEwNDM0NCBMNyw2LjI1NTc3ODMxIFoiIGlkPSJDb21iaW5lZC1TaGFwZSIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC0xKSI+PC9wYXRoPgogICAgICAgICAgICA8cGF0aCBkPSJNOCw4IEM4LjI3NjE0MjM3LDggOC41LDcuMjc2MTQyMzcgOC41LDcgQzguNSw2LjcyMzg1NzYzIDguMjc2MTQyMzcsNi41IDgsNi41IEM3LjcyMzg1NzYzLDYuNSA3LjUsNi43MjM4NTc2MyA3LjUsNyBDNy41LDcuMjc2MTQyMzcgNy43MjM4NTc2Myw4IDgsOCBaIiBpZD0iT3ZhbC0yNyIgZmlsbD0idXJsKCNsaW5lYXJHcmFkaWVudC01KSI+PC9wYXRoPgogICAgICAgIDwvZz4KICAgIDwvZz4KPC9zdmc+"
                                        alt="Portuguese" data-cs-custom-select="item-flag">
                                </div>
                                <span>Portuguese</span>
                            </div>
                        </div>
                    </div>
                </div>
                <div id="bscookieconsent_close" style="display: none" tabindex="0" role="button" aria-label="Close">×</div>
            </div>
            <div id="bscookieconsent_header"
                data-cs-i18n-text="{&quot;de&quot;:&quot;Diese Webseite verwendet Cookies.&quot;,&quot;fr&quot;:&quot;Ce site Web utilise des cookies&quot;,&quot;it&quot;:&quot;Questo sito web utilizza cookie&quot;,&quot;es&quot;:&quot;Ese sitio web utiliza cookies&quot;,&quot;nl&quot;:&quot;Deze website maakt gebruik van cookies.&quot;,&quot;pt&quot;:&quot;Este website usa cookies&quot;,&quot;en&quot;:&quot;This website uses cookies&quot;}">
                Ta strona używa ciasteczek </div>
            <div id="bscookieconsent_description">
                <span data-cs-desc-box="true"
                    data-cs-i18n-text="{&quot;de&quot;:&quot;Wir verwenden Cookies, um die Benutzerfreundlichkeit unserer Website zu verbessern. Durch die weitere Nutzung unserer Webseite stimmen Sie der Verwendung von Cookies gem\u00e4\u00df unserer Cookie-Richtlinie zu.&quot;,&quot;fr&quot;:&quot;Notre site Web utilise des cookies pour am\u00e9liorer l&amp;#39;exp\u00e9rience utilisateur. En utilisant notre site Web, vous acceptez tous les cookies conform\u00e9ment \u00e0 notre Politique relative aux cookies.&quot;,&quot;it&quot;:&quot;Questo sito web utilizza i cookie per migliorare la tua esperienza di navigazione. Utilizzando il nostro sito web acconsenti a tutti i cookie in conformit\u00e0 con la nostra policy per i cookie.&quot;,&quot;es&quot;:&quot;Este sitio web usa cookies para mejorar la experiencia del usuario. Al utilizar nuestro sitio web, usted acepta todas las cookies de acuerdo con nuestra Pol\u00edtica de cookies.&quot;,&quot;nl&quot;:&quot;Deze website gebruikt cookies om uw gebruikerservaring te verbeteren. Door onze website te gebruiken, stemt u in met alle cookies in overeenstemming met ons Cookiebeleid.&quot;,&quot;pt&quot;:&quot;Este website usa cookies para melhorar a experi\u00eancia do usu\u00e1rio. Ao utilizar o nosso website, estar\u00e1 a concordar com todos os cookies de acordo com nossa Pol\u00edtica de Cookies.&quot;,&quot;en&quot;:&quot;We use cookies to improve user experience. Choose what cookies you allow us to use. You can read more about our Cookie Policy in our&quot;}"
                    data-cs-i18n-read="We use cookies to improve user experience. Choose what cookies you allow us to use. You can read more about our Cookie Policy in our">
                    Używamy plików cookie, aby poprawić komfort użytkowania. Wybierz, jakie pliki cookie pozwalasz nam używać. Możesz przeczytać więcej w naszej </span>



                <a id="bscookieconsent_readmore"
                    data-cs-i18n-text="{&quot;de&quot;:&quot;Weitere Informationen&quot;,&quot;fr&quot;:&quot;En savoir plus&quot;,&quot;it&quot;:&quot;Leggi di pi\u00f9&quot;,&quot;es&quot;:&quot;M\u00e1s informaci\u00f3n&quot;,&quot;nl&quot;:&quot;Lees verder&quot;,&quot;pt&quot;:&quot;Ler mais&quot;,&quot;en&quot;:&quot;Privacy policy&quot;}"
                    data-cs-i18n-url="{&quot;de&quot;:&quot;\/de\/legal\/privacy-policy&quot;,&quot;fr&quot;:&quot;\/fr\/legal\/privacy-policy&quot;,&quot;it&quot;:&quot;\/it\/legal\/privacy-policy&quot;,&quot;es&quot;:&quot;\/es\/legal\/privacy-policy&quot;,&quot;nl&quot;:&quot;&quot;,&quot;pt&quot;:&quot;&quot;,&quot;en&quot;:&quot;\/privacy-policy.html&quot;}"
                    href="${window.location.host == 'ebi.org.pl' ? 'https://ebi.org.pl/new_site/polityka-prywatnosci/' : 'https://firmotron.pl/cookies'}" target="_blank" aria-label="Privacy policy, opens a new window">
                    polityce cookie</a>.

            </div>
            <div id="bscookieconsent_checkboxs">

                <div class="bscookieconsent_checkbox">
                    <div class="mdc-checkbox">
                        <input tabindex="0" id="bscookieconsent_category_strict" data-bscookieconsent="checkbox-input"
                            type="checkbox" class="mdc-checkbox__native-control bscookieconsent_checkbox_input"
                            value="strict" disabled="" checked="">
                        <div class="mdc-checkbox__background">
                            <svg role="none" class="mdc-checkbox__checkmark" viewBox="0 0 24 24">
                                <path class="mdc-checkbox__checkmark-path" fill="none"
                                    d="M1.73,12.91 8.1,19.28 22.79,4.59"></path>
                            </svg>
                        </div>
                    </div>
                    <label class="bscookieconsent_checkbox_label" for="bscookieconsent_category_strict">
                        <span class="bscookieconsent_checkbox_text"
                            data-cs-i18n-text="{&quot;de&quot;:&quot;Unbedingt erforderlich&quot;,&quot;fr&quot;:&quot;Strictement n\u00e9cessaires&quot;,&quot;it&quot;:&quot;Strettamente necessari&quot;,&quot;es&quot;:&quot;Cookies estrictamente necesarias&quot;,&quot;nl&quot;:&quot;Strikt noodzakelijk&quot;,&quot;pt&quot;:&quot;Estritamente necess\u00e1rios&quot;,&quot;en&quot;:&quot;Strictly Necessary&quot;}">
                            Niezbędne </span>
                    </label>
                </div>


                <div class="bscookieconsent_checkbox">
                    <div class="mdc-checkbox">
                        <input tabindex="0" id="bscookieconsent_category_performance" data-bscookieconsent="checkbox-input"
                            type="checkbox" class="mdc-checkbox__native-control bscookieconsent_checkbox_input"
                            value="performance">
                        <div class="mdc-checkbox__background">
                            <svg role="none" class="mdc-checkbox__checkmark" viewBox="0 0 24 24">
                                <path class="mdc-checkbox__checkmark-path" fill="none"
                                    d="M1.73,12.91 8.1,19.28 22.79,4.59"></path>
                            </svg>
                        </div>
                    </div>
                    <label class="bscookieconsent_checkbox_label" for="bscookieconsent_category_performance">
                        <span class="bscookieconsent_checkbox_text"
                            data-cs-i18n-text="{&quot;de&quot;:&quot;Performance&quot;,&quot;fr&quot;:&quot;Performance&quot;,&quot;it&quot;:&quot;Performance&quot;,&quot;es&quot;:&quot;Cookies de rendimiento&quot;,&quot;nl&quot;:&quot;Prestatie&quot;,&quot;pt&quot;:&quot;Desempenho&quot;,&quot;en&quot;:&quot;Performance&quot;}">
                            Analityczne </span>
                    </label>
                </div>


                <div class="bscookieconsent_checkbox">
                    <div class="mdc-checkbox">
                        <input tabindex="0" id="bscookieconsent_category_targeting" data-bscookieconsent="checkbox-input"
                            type="checkbox" class="mdc-checkbox__native-control bscookieconsent_checkbox_input"
                            value="targeting">
                        <div class="mdc-checkbox__background">
                            <svg role="none" class="mdc-checkbox__checkmark" viewBox="0 0 24 24">
                                <path class="mdc-checkbox__checkmark-path" fill="none"
                                    d="M1.73,12.91 8.1,19.28 22.79,4.59"></path>
                            </svg>
                        </div>
                    </div>
                    <label class="bscookieconsent_checkbox_label" for="bscookieconsent_category_targeting">
                        <span class="bscookieconsent_checkbox_text"
                            data-cs-i18n-text="{&quot;de&quot;:&quot;Targeting&quot;,&quot;fr&quot;:&quot;Ciblage&quot;,&quot;it&quot;:&quot;Targeting&quot;,&quot;es&quot;:&quot;Cookies de preferencias&quot;,&quot;nl&quot;:&quot;Targeting&quot;,&quot;pt&quot;:&quot;Direcionamento&quot;,&quot;en&quot;:&quot;Targeting&quot;}">
                            Marketingowe </span>
                    </label>
                </div>


                <div class="bscookieconsent_checkbox">
                    <div class="mdc-checkbox">
                        <input tabindex="0" id="bscookieconsent_category_unclassified" data-bscookieconsent="checkbox-input"
                            type="checkbox" class="mdc-checkbox__native-control bscookieconsent_checkbox_input"
                            value="unclassified">
                        <div class="mdc-checkbox__background">
                            <svg role="none" class="mdc-checkbox__checkmark" viewBox="0 0 24 24">
                                <path class="mdc-checkbox__checkmark-path" fill="none"
                                    d="M1.73,12.91 8.1,19.28 22.79,4.59"></path>
                            </svg>
                        </div>
                    </div>
                    <label class="bscookieconsent_checkbox_label" for="bscookieconsent_category_unclassified">
                        <span class="bscookieconsent_checkbox_text"
                            data-cs-i18n-text="{&quot;de&quot;:&quot;Unklassifizierte&quot;,&quot;fr&quot;:&quot;Non classifi\u00e9s&quot;,&quot;it&quot;:&quot;Non classificati&quot;,&quot;es&quot;:&quot;Cookies no clasificadas&quot;,&quot;nl&quot;:&quot;Niet-geclassificeerd&quot;,&quot;pt&quot;:&quot;N\u00e3o classificados&quot;,&quot;en&quot;:&quot;Unclassified&quot;}">
                            Funkcjonalne </span>
                    </label>
                </div>

            </div>
            <div id="bscookieconsent_buttons">
                <div id="bscookieconsent_accept_all" tabindex="0" role="button"
                    data-cs-i18n-text="{&quot;de&quot;:&quot;Alle akzeptieren&quot;,&quot;fr&quot;:&quot;Accepter tout&quot;,&quot;it&quot;:&quot;Accetta tutto&quot;,&quot;es&quot;:&quot;Aceptar todo&quot;,&quot;nl&quot;:&quot;Alles accepteren&quot;,&quot;pt&quot;:&quot;Aceitar todos&quot;,&quot;en&quot;:&quot;Accept all&quot;}">
                Zaakceptuj wszystkie </div>
                <div id="bscookieconsent_accept" tabindex="0" role="button"
                    data-cs-i18n-text="{&quot;de&quot;:&quot;Alle akzeptieren&quot;,&quot;fr&quot;:&quot;Accepter tout&quot;,&quot;it&quot;:&quot;Accetta tutto&quot;,&quot;es&quot;:&quot;Aceptar todo&quot;,&quot;nl&quot;:&quot;Alles accepteren&quot;,&quot;pt&quot;:&quot;Aceitar todos&quot;,&quot;en&quot;:&quot;Accept all&quot;}">
                Zaakceptuj wybrane </div>
                <div id="bscookieconsent_reject" tabindex="0" role="button"
                    data-cs-i18n-text="{&quot;de&quot;:&quot;Alle ablehnen&quot;,&quot;fr&quot;:&quot;Refuser tout&quot;,&quot;it&quot;:&quot;Rifiuta tutto&quot;,&quot;es&quot;:&quot;Rechazar todo&quot;,&quot;nl&quot;:&quot;Alles afwijzen&quot;,&quot;pt&quot;:&quot;Recusar todos&quot;,&quot;en&quot;:&quot;Decline all&quot;}">
                    Odrzuć wszystkie </div>
            </div>

            <div id="bscookieconsent_manage_wrap" tabindex="0" role="button">
                <div id="bscookieconsent_manage">
                    <!-- <svg role="none" id="bscookieconsent_manageicon" viewBox="0 0 9.62 9.57">
                        <g id="cs-manage-btn">
                            <g id="cs-manage-btn-1-2">
                                <path class="bscookieconsent_gear"
                                    d="M9.46,6.06l-1.1-.78c0-.16.06-.31.06-.47a1.27,1.27,0,0,0-.06-.47L9.57,3.4l-1.15-2L7,1.93a2.74,2.74,0,0,0-.83-.47L6,0H3.61L3.35,1.46a7.14,7.14,0,0,0-.79.47L1.15,1.36,0,3.4l1.15.94c0,.16,0,.31,0,.47a1.51,1.51,0,0,0,0,.47l-1,.78A.75.75,0,0,0,0,6.17l1.15,2,1.41-.58a2.49,2.49,0,0,0,.84.47l.21,1.47H6a.53.53,0,0,1,0-.21L6.22,8.1a4,4,0,0,0,.84-.47l1.41.58,1.15-2A.75.75,0,0,0,9.46,6.06Zm-4.65.19A1.47,1.47,0,1,1,6.28,4.78,1.47,1.47,0,0,1,4.81,6.25Z">
                                </path>
                            </g>
                        </g>
                    </svg>
                    <span data-cs-show-title="cookie-script"
                        data-cs-i18n-text="{&quot;de&quot;:&quot;Details anzeigen&quot;,&quot;fr&quot;:&quot;Afficher les d\u00e9tails&quot;,&quot;it&quot;:&quot;Mostra dettagli&quot;,&quot;es&quot;:&quot;Mostrar detalles&quot;,&quot;nl&quot;:&quot;Details weergeven&quot;,&quot;pt&quot;:&quot;Mostrar detalhes&quot;,&quot;en&quot;:&quot;Show details&quot;}">
                        Show details </span>
                    <span style="display: none" data-cs-hide-title="cookie-script"
                        data-cs-i18n-text="{&quot;de&quot;:&quot;Details ausblenden&quot;,&quot;fr&quot;:&quot;Masquer les d\u00e9tails&quot;,&quot;it&quot;:&quot;Nascondi dettagli&quot;,&quot;es&quot;:&quot;Ocultar detalles&quot;,&quot;nl&quot;:&quot;Details verbergen&quot;,&quot;pt&quot;:&quot;Esconder detalhes&quot;,&quot;en&quot;:&quot;Hide details&quot;}">
                        Hide details </span> -->
                </div>
            </div>
            <div class="bscookieconsent_hidden" id="bscookieconsent_cookietablewrap">
            </div>

        </div>
`

 var cookiePolitic = ''
function initPopup(params) {
    var wrapper = document.createElement('div');
    wrapper.id = 'bscookieconstent_wrapper';
    wrapper.innerHTML = popupHtml

    document.body.appendChild(wrapper);
    var acceptAllButton = document.getElementById('bscookieconsent_accept_all')
    var acceptButton = document.getElementById('bscookieconsent_accept')
    var declineButton = document.getElementById('bscookieconsent_reject')
    var closeButton = document.getElementById('bscookieconsent_close')
    var openButton = document.getElementById('bscookieconsent_open')
    acceptAllButton.addEventListener('click', function () { saveCookies('ALL') })
    acceptButton.addEventListener('click', saveCookies)
    declineButton.addEventListener('click', rejectCookies)
    closeButton.addEventListener('click', closePopup)
    openButton.addEventListener('click', openPopup)
}

function openPopup() {
    userPreferences = getCookie("bscookieconsent");
    if (userPreferences) {
        userPreferences = JSON.parse(userPreferences)
        var checkboxPerformance = document.getElementById('bscookieconsent_category_performance');
        var checkboxTargeting = document.getElementById('bscookieconsent_category_targeting');
        var checkboxAnalitic = document.getElementById('bscookieconsent_category_unclassified');
        checkboxPerformance.checked = userPreferences?.performance == true
        checkboxTargeting.checked = userPreferences?.marketing == true
        checkboxAnalitic.checked = userPreferences?.analitic == true
    }
    document.getElementById('bscookieconsent_injected').style.display = 'block';
}

function closePopup() {
    document.getElementById('bscookieconsent_injected').style.display = 'none';
}

function rejectCookies() {
    // let preferences = {
    //     necessery: false,
    //     performance: false,
    //     marketing: false,
    //     analitic: false
    // }
    // setCookie("bscookieconsent", JSON.stringify(preferences), 100, "." + window.location.hostname);
    // userPreferences = preferences
    // updateGtag()
    closePopup();
}

function getDomainName() {
    var url = window.location.hostname
    var domain = url.replace(/(^\w+:|^)\/\/(www\.)?/, '');
    domain = domain.split('/')[0];
    var parts = domain.split('.');
    if (parts.length > 2) {
        domain = parts.slice(-2).join('.');
    }
    return domain;
}

function saveCookies(type) {
    let preferences = {
        necessery: true,
        performance: type == 'ALL' ? true : document.getElementById('bscookieconsent_category_performance').checked,
        marketing: type == 'ALL' ? true : document.getElementById('bscookieconsent_category_targeting').checked,
        analitic: type == 'ALL' ? true : document.getElementById('bscookieconsent_category_unclassified').checked
    }
    setCookie("bscookieconsent", JSON.stringify(preferences), 100, "." + getDomainName());
    userPreferences = preferences
    updateGtag()
    closePopup(); // Zamknięcie popupa po zapisaniu zgód
}

function setCookie(name, value, days, domain) {
    var expires = "";
    if (days) {
        var date = new Date();
        date.setTime(date.getTime() + (days * 24 * 60 * 60 * 1000));
        expires = "; expires=" + date.toUTCString();
    }
    var cookieString = name + "=" + (value || "") + expires + "; path=/";
    if (domain) {
        cookieString += "; domain=" + domain;
    }
    document.cookie = cookieString;
}

function getCookie(name) {
    var nameEQ = name + "=";
    var cookiesArray = document.cookie.split(';');
    for (var i = 0; i < cookiesArray.length; i++) {
        var cookie = cookiesArray[i];
        while (cookie.charAt(0) == ' ') {
            cookie = cookie.substring(1, cookie.length);
        }
        if (cookie.indexOf(nameEQ) == 0) {
            return cookie.substring(nameEQ.length, cookie.length);
        }
    }
    return null;
}

var userPreferences;
function checkCookieConsent() {
    userPreferences = getCookie("bscookieconsent");
    if (!userPreferences) {
        userPreferences = JSON.parse(userPreferences)
        var checkboxPerformance = document.getElementById('bscookieconsent_category_performance');
        var checkboxTargeting = document.getElementById('bscookieconsent_category_targeting');
        var checkboxAnalitic = document.getElementById('bscookieconsent_category_unclassified');
        checkboxPerformance.checked = true
        checkboxTargeting.checked = userPreferences?.marketing == true
        checkboxAnalitic.checked = true
        openPopup();
        updateGtag()
    }
}

function updateGtag() {
    gtag("consent", "update", {
        ad_storage: userPreferences?.marketing == true ? "granted" : "denied",
        analytics_storage: userPreferences?.analitic == true ? "granted" : "denied",
        ad_user_data: userPreferences?.marketing == true ? "granted" : "denied",
        ad_personalization: userPreferences?.marketing == true ? "granted" : "denied",
        functionality_storage: userPreferences?.performance == true ? "granted" : "denied",
        personalization_storage: userPreferences?.performance == true ? "granted" : "denied"
    });
}

// document.addEventListener('DOMContentLoaded', function () {
//     gtag("consent", "default", {
//         ad_storage: "denied",
//         analytics_storage: "denied",
//         ad_user_data: "denied",
//         ad_personalization: "denied",
//         functionality_storage: "denied",
//         personalization_storage: "denied"
//     });
//     // Tutaj możesz wywołać swoją funkcję
//     initPopup();
//     setTimeout(() => {
//         checkCookieConsent();
//     }, 3000)
// });
var gtag;

function bscookieconsent_init() {
    if (typeof (gtag) == 'undefined' || !gtag) {
        var scriptElement = document.createElement('script');
        scriptElement.src = 'https://www.googletagmanager.com/gtag/js?id=UA-43725636-2';
        document.head.appendChild(scriptElement);
        window.dataLayer = window.dataLayer || [];
        gtag = () => { dataLayer.push(arguments); }
        gtag('js', new Date());
        gtag('config', 'UA-43725636-2');
    }
    setTimeout(() => {

        gtag("consent", "default", {
            ad_storage: "denied",
            analytics_storage: "granted",
            ad_user_data: "denied",
            ad_personalization: "denied",
            functionality_storage: "granted",
            personalization_storage: "granted"
        });
        // Tutaj możesz wywołać swoją funkcję
        initPopup();
        checkCookieConsent();
    }, 5000)

}
bscookieconsent_init()