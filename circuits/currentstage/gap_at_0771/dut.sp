* Analog Circuits SKY130, analogtobi_0771. See docs/source-audit.md.
.subckt gap_at_0771 ib1 ib2 iout2 vdd vin1 vin2 vout1 vss
R1 vdd iout2 10k
R2 vdd vout1 10k
${prefix}3 ib1 vin2 ib2 vss ${nmos} ${width}
${prefix}4 ib1 vin1 ib2 vss ${nmos} ${mir}
${prefix}5 iout2 vin2 ib2 vss ${nmos} ${mir}
${prefix}6 vout1 vin1 ib1 vss ${nmos} ${mir}
.ends gap_at_0771
