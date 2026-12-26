* Adapted from Analog Circuits SKY130. analogtobi_2039, core. See docs/blocks.md.
.subckt blk_at_2039 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 n6 vin1 n10 vss ${nmos} ${width}
${prefix}3 n7 vin2 n10 vss ${nmos} ${width}
${prefix}4 n10 n8 vss vss ${nmos} ${width}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vdd vdd ${pmos} ${mir}
C8 vout1 n6 1p
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n8 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
R13 vdd n9 10k
${prefix}14 n11 n9 vss vss ${nmos} ${width}
${prefix}15 n9 n9 vss vss ${nmos} ${width}
${prefix}16 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}17 n9 n11 vdd vdd ${pmos} ${mir}
.ends blk_at_2039
