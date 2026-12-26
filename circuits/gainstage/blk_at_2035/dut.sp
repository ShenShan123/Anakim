* Adapted from Analog Circuits SKY130. analogtobi_2035, core. See docs/blocks.md.
.subckt blk_at_2035 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 n6 vin1 n11 vss ${nmos} ${width}
${prefix}3 n7 vin2 n11 vss ${nmos} ${width}
${prefix}4 n11 n8 vss vss ${nmos} ${width}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vdd vdd ${pmos} ${mir}
C8 vout1 n6 1p
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n9 vdd vdd ${pmos} ${mir}
R13 n10 vss 10k
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n9 vb1 n10 vss ${nmos} ${width}
.ends blk_at_2035
