* AnalogGym, gym_fe_07. See docs/source-audit.md.
.subckt gap_gym_fe_07 vdd vout1 vss
${prefix}1 vdd n3 n3 vss ${nmos} ${width}
${prefix}2 n3 n3 vss vss ${nmos} ${mir}
${prefix}3 vout1 vout1 n3 vss ${nmos} ${mir}
${prefix}4 vdd vout1 vout1 vss ${nmos} ${mir}
.ends gap_gym_fe_07
