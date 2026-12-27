* AnalogGym, gym_fe_23. See docs/source-audit.md.
.subckt gap_gym_fe_23 vdd vout1 vss
${prefix}1 n3 vout1 vout1 vss ${nmos} ${width}
${prefix}2 vout1 vss vss vss ${nmos} ${mir}
${prefix}3 n3 vss vss vss ${nmos} ${mir}
${prefix}4 vdd n3 n3 vss ${nmos} ${mir}
.ends gap_gym_fe_23
