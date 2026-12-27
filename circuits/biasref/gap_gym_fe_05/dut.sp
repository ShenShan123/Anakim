* AnalogGym, gym_fe_05. See docs/source-audit.md.
.subckt gap_gym_fe_05 vdd vout1 vss
${prefix}1 vout1 vout1 vss vss ${nmos} ${width}
${prefix}2 vout1 vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_05
