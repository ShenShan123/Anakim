* Analog Circuits SKY130, analogtobi_0069. See docs/source-audit.md.
.subckt gap_at_0069 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vin2 vss vss ${nmos} ${width}
${prefix}2 vout1 vin1 vss vss ${nmos} ${mir}
R3 vdd vout2 10k
R4 vdd vout1 10k
.ends gap_at_0069
