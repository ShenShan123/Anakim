* AnalogGym, gym_fe_15. See docs/source-audit.md.
.subckt gap_gym_fe_15 vdd vout1 vss
${prefix}1 vout1 vout1 vss vss ${nmos} ${width}
${prefix}2 n4 vss vss vss ${nmos} ${mir}
${prefix}3 n3 vss vout1 vss ${nmos} ${mir}
${prefix}4 n3 n3 vss vss ${nmos} ${mir}
${prefix}5 vdd vss n3 vss ${nmos} ${mir}
${prefix}6 vdd vss n4 vss ${nmos} ${mir}
.ends gap_gym_fe_15
