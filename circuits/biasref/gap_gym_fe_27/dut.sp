* AnalogGym, gym_fe_27. See docs/source-audit.md.
.subckt gap_gym_fe_27 vdd vout1 vss
${prefix}1 n3 n3 vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 n3 n3 ${nmos} ${mir}
${prefix}3 vdd vout1 vout1 vout1 ${nmos} ${mir}
${prefix}4 vdd vout1 vout1 vout1 ${nmos} ${mir}
.ends gap_gym_fe_27
