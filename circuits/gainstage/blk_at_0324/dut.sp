* Adapted from Analog Circuits SKY130. analogtobi_0324, core. See docs/blocks.md.
.subckt blk_at_0324 ib1 vb1 vb2 vb3 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n11 vss ${nmos} ${width}
${prefix}2 n10 vb1 n12 vss ${nmos} ${width}
${prefix}3 n11 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n10 vss vss ${nmos} ${width}
${prefix}5 n9 vout1 ib1 vss ${nmos} ${width}
${prefix}6 n8 vin1 ib1 vss ${nmos} ${width}
C7 vout1 vss 1p
${prefix}8 n9 vb3 vdd vdd ${pmos} ${mir}
${prefix}9 n8 vb3 vdd vdd ${pmos} ${mir}
${prefix}10 vout1 vb2 n9 vdd ${pmos} ${mir}
${prefix}11 n10 vb2 n8 vdd ${pmos} ${mir}
.ends blk_at_0324
