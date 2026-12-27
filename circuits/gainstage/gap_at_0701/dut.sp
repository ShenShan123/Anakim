* Analog Circuits SKY130, analogtobi_0701. See docs/source-audit.md.
.subckt gap_at_0701 ib1 vdd vin1 vin2 vout1 vout2 vss
R1 n8 vin1 10k
R2 vin2 n7 10k
R3 vdd vout2 10k
R4 vdd vout1 10k
${prefix}5 vout1 n9 ib1 vss ${nmos} ${width}
${prefix}6 vout2 n7 ib1 vss ${nmos} ${mir}
${prefix}7 vout1 n8 ib1 vss ${nmos} ${mir}
${prefix}8 vout2 n9 ib1 vss ${nmos} ${mir}
.ends gap_at_0701
