* AnalogGym, gym_fe_16. See docs/source-audit.md.
.subckt gap_gym_fe_16 vdd vout1 vss
${prefix}1 vdd vss vout1 vss ${nmos} ${width}
${prefix}2 vout1 vout1 vss vss ${nmos} ${mir}
.ends gap_gym_fe_16
