* Analog Circuits SKY130, analogtobi_0278. See docs/source-audit.md.
.subckt gap_at_0278 vdd vin1 vout1 vss
R1 n4 vout1 10k
R2 vin1 n4 10k
${prefix}3 vout1 n4 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n4 vss vss ${nmos} ${width}
.ends gap_at_0278
