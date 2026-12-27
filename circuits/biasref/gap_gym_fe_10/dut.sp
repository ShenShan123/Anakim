* AnalogGym, gym_fe_10. See docs/source-audit.md.
.subckt gap_gym_fe_10 vdd vout1 vss
${prefix}1 vout1 n3 vss vss ${nmos} ${width}
${prefix}2 n3 n3 vout1 vss ${nmos} ${mir}
${prefix}3 vdd vss n3 vss ${nmos} ${mir}
.ends gap_gym_fe_10
