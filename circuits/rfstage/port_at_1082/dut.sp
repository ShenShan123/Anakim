* Analog Circuits SKY130, analogtobi_1082. See docs/source-audit.md.
.subckt port_at_1082 vb1 vdd vin1 vout1 vout2 vss
R1 vin1 vss 10k
R2 vdd vout2 10k
R3 vdd vout1 10k
${prefix}4 vout2 vin1 vss vss ${nmos} ${width}
${prefix}5 vout1 vb1 vin1 vss ${nmos} ${mir}
.ends port_at_1082
