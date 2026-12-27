* Analog Circuits SKY130, analogtobi_1083. See docs/source-audit.md.
.subckt port_at_1083 vb1 vdd vin1 vout1 vss
R1 vdd n5 10k
R2 vin1 vss 10k
R3 vdd vout1 10k
${prefix}4 vout1 n5 vss vss ${nmos} ${width}
${prefix}5 vout1 vin1 vss vss ${nmos} ${mir}
${prefix}6 n5 vb1 vin1 vss ${nmos} ${mir}
.ends port_at_1083
