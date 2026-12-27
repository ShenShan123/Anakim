* Analog Circuits SKY130, analogtobi_0080. See docs/source-audit.md.
.subckt gap_at_0080 ib1 vcont1 vcont2 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
R1 vdd vout2 10k
R2 vdd vout1 10k
${prefix}3 n12 vcont1 ib1 vss ${nmos} ${width}
${prefix}4 n11 vcont2 ib1 vss ${nmos} ${mir}
${prefix}5 vout1 vin4 n11 vss ${nmos} ${mir}
${prefix}6 vout2 vin3 n11 vss ${nmos} ${mir}
${prefix}7 vout2 vin2 n12 vss ${nmos} ${mir}
${prefix}8 vout1 vin1 n12 vss ${nmos} ${mir}
.ends gap_at_0080
