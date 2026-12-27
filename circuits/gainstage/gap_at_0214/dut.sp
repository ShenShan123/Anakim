* Analog Circuits SKY130, analogtobi_0214. See docs/source-audit.md.
.subckt gap_at_0214 vdd vin1 vout1 vss
${prefix}1 vin1 vout1 vss vss ${nmos} ${width}
${prefix}2 vdd vin1 vout1 vss ${nmos} ${mir}
R3 vss vout1 10k
.ends gap_at_0214
