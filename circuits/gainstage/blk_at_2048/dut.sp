* Adapted from Analog Circuits SKY130. analogtobi_2048, core. See docs/blocks.md.
.subckt blk_at_2048 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n6 vin1 n11 vss ${nmos} ${width}
${prefix}3 n8 vin2 n11 vss ${nmos} ${width}
${prefix}4 n11 n9 vss vss ${nmos} ${width}
${prefix}5 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vdd vdd ${pmos} ${mir}
C8 vout1 n6 1p
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 n10 vss vss ${nmos} ${width}
${prefix}11 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
R13 n7 vss 10k
R14 vdd n10 10k
${prefix}15 n10 n10 n7 vss ${nmos} ${width}
.ends blk_at_2048
