* AnalogGym, gym_fe_04. See docs/source-audit.md.
.subckt gap_gym_fe_04 vdd vout1 vss
${prefix}1 vout1 vss vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_04
