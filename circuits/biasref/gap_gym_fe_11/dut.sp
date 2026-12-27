* AnalogGym, gym_fe_11. See docs/source-audit.md.
.subckt gap_gym_fe_11 vdd vout1 vss
${prefix}1 vout1 n3 vss vss ${nmos} ${width}
${prefix}2 n3 n3 vout1 vss ${nmos} ${mir}
${prefix}3 n4 vss n3 vss ${nmos} ${mir}
${prefix}4 vdd vss n4 vss ${nmos} ${mir}
.ends gap_gym_fe_11
