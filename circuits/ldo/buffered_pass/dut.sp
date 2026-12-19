* PMOS pass transistor with a finite-resistance ideal unity-gain gate buffer.
.subckt buffered_pass vref out bias vdd vss
${prefix}1 ref fb src vss ${nmos} ${inp}
${prefix}2 gate vref src vss ${nmos} ${inp}
${prefix}3 ref ref vdd vdd ${pmos} ${mir}
${prefix}4 gate ref vdd vdd ${pmos} ${mir}
${prefix}5 src bias vss vss ${nmos} ${tail}
${prefix}6 out buf vdd vdd ${pmos} ${drive} M=8
Ebuf drive_node vss vol='v(gate)'
Rbuf drive_node buf 2k
Rtop out fb 100k
Rbot fb vss 400k
Cgate gate vss 'ccpf*1p'
.ends buffered_pass
