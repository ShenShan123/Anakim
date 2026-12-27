* Analog Circuits SKY130, analogtobi_0097. See docs/source-audit.md.
.subckt gap_at_0097 ib1 vdd vin1 vin2 vout1 vout2 vss
R1 vout1 vdd 10k
R2 vout2 vdd 10k
${prefix}3 vout2 vin2 ib1 vss ${nmos} ${width}
${prefix}4 vout1 vin1 ib1 vss ${nmos} ${mir}
.ends gap_at_0097
