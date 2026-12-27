* Analog Circuits SKY130, analogtobi_0907. See docs/source-audit.md.
.subckt gap_at_0907 ib1 ib2 ib3 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 ib3 vb1 ib2 vdd ${pmos} ${mir}
${prefix}2 ib3 vin1 ib1 vdd ${pmos} ${mir}
${prefix}3 n9 vin2 ib1 vdd ${pmos} ${mir}
${prefix}4 vout1 ib3 vss vss ${nmos} ${width}
${prefix}5 ib3 n9 vss vss ${nmos} ${width}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
R7 vdd vout1 10k
C8 vout1 ib2 1p
.ends gap_at_0907
