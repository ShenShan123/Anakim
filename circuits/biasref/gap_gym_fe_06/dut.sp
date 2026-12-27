* AnalogGym, gym_fe_06. See docs/source-audit.md.
.subckt gap_gym_fe_06 vdd vout1 vss
${prefix}1 n3 n3 vss vss ${nmos} ${width}
${prefix}2 vdd vout1 vout1 vss ${nmos} ${mir}
${prefix}3 vout1 vout1 n3 vss ${nmos} ${mir}
.ends gap_gym_fe_06
