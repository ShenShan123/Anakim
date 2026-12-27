* Analog Circuits SKY130, analogtobi_0168. See docs/source-audit.md.
.subckt gap_at_0168 vdd vin1 vout1 vss
R1 vin1 n4 10k
R2 vdd vout1 10k
R3 vdd n5 10k
${prefix}4 vout1 n5 vss vss ${nmos} ${width}
${prefix}5 n5 n4 vss vss ${nmos} ${mir}
.ends gap_at_0168
