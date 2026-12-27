* Analog Circuits SKY130, analogtobi_0910. See docs/source-audit.md.
.subckt gap_at_0910 ib1 ib2 ib3 ib4 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 ib4 vss vss ${nmos} ${width}
${prefix}2 ib4 vb1 ib2 vss ${nmos} ${mir}
${prefix}3 vdd ib3 ib2 vss ${nmos} ${mir}
${prefix}4 ib3 vin2 ib1 vss ${nmos} ${mir}
${prefix}5 vdd vin1 ib1 vss ${nmos} ${mir}
C6 vout1 ib3 1p
C7 vout1 ib4 1p
R8 vdd vout1 10k
.ends gap_at_0910
