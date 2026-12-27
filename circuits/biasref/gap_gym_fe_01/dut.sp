* AnalogGym, gym_fe_01. See docs/source-audit.md.
.subckt gap_gym_fe_01 vdd vout1 vss
${prefix}1 vout1 n3 vss vss ${nmos} ${width}
${prefix}2 vdd n3 vout1 vss ${nmos} ${mir}
${prefix}3 vss vss vss vss ${nmos} ${mir}
${prefix}4 n3 n3 vss vss ${nmos} ${mir}
${prefix}5 vdd n3 vss vss ${nmos} ${mir}
${prefix}6 vdd vdd n3 vss ${nmos} ${mir}
.ends gap_gym_fe_01
