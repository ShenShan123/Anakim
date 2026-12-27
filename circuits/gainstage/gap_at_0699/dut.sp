* Analog Circuits SKY130, analogtobi_0699. See docs/source-audit.md.
.subckt gap_at_0699 ib1 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout1 10k
R2 vdd vout2 10k
${prefix}3 vout1 vin1 ib1 vss ${nmos} ${width}
${prefix}4 vout2 vin2 ib1 vss ${nmos} ${mir}
C5 vdd vout2 1p
C6 vdd vout1 1p
.ends gap_at_0699
