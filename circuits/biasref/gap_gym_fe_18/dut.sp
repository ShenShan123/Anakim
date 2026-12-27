* AnalogGym, gym_fe_18. See docs/source-audit.md.
.subckt gap_gym_fe_18 vdd vout1 vss
${prefix}1 vss vss vout1 vout1 ${pmos} ${mir}
${prefix}2 vdd vout1 vout1 vss ${nmos} ${width}
.ends gap_gym_fe_18
