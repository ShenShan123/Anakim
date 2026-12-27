* Analog Circuits SKY130, analogtobi_0082. See docs/source-audit.md.
.subckt gap_at_0082 ib1 vcont1 vcont2 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout2 10k
R2 vdd vout1 10k
${prefix}3 n10 vin2 ib1 vss ${nmos} ${width}
${prefix}4 vout1 vcont2 n10 vss ${nmos} ${mir}
${prefix}5 vout2 vcont1 n10 vss ${nmos} ${mir}
${prefix}6 vout2 vcont2 n9 vss ${nmos} ${mir}
${prefix}7 vout1 vcont1 n9 vss ${nmos} ${mir}
${prefix}8 n9 vin1 ib1 vss ${nmos} ${mir}
.ends gap_at_0082
