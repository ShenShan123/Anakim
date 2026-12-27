* Analog Circuits SKY130, analogtobi_0947. See docs/source-audit.md.
.subckt gap_at_0947 vdd vout1 vss
${prefix}1 n12 n4 n7 vss ${nmos} ${width}
${prefix}2 n4 n4 n9 vss ${nmos} ${width}
${prefix}3 vout1 n5 n8 vdd ${pmos} ${mir}
${prefix}4 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n4 n5 n13 vdd ${pmos} ${mir}
${prefix}7 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n5 n11 vdd ${pmos} ${mir}
R9 vout1 n6 10k
R10 n7 n10 10k
D11 n6 vss external_d
.model external_d D is=1e-14 n=1 rs=1
D12 n9 vss external_d
D13 n10 vss external_d
.ends gap_at_0947
