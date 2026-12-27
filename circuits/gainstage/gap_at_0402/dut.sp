* Analog Circuits SKY130, analogtobi_0402. See docs/source-audit.md.
.subckt gap_at_0402 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout2 10k
R2 vdd vout1 10k
${prefix}3 n8 vin2 ib1 vss ${nmos} ${width}
${prefix}4 n9 vin1 ib1 vss ${nmos} ${mir}
${prefix}5 vout2 vb1 n8 vss ${nmos} ${mir}
${prefix}6 vout1 vb1 n9 vss ${nmos} ${mir}
.ends gap_at_0402
