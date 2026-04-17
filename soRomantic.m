function soRomantic()
    delay_time = 0.05;
    orientation_axis = [0, 0, 1] / norm([0, 0, 1]);
    
    fig = figure('Color', '#1A1A1A', 'Position', [100, 100, 1000, 600]);
    ax = axes('Parent', fig, 'Color', '#1A1A1A', 'XColor', 'none', 'YColor', 'none', 'ZColor', 'none');
    view(ax, [15 20]); axis(ax, 'equal');
    xlim(ax, [-4 4]); ylim(ax, [-4 4]); zlim(ax, [-3 4]);
    
    camlight('headlight'); camlight('left'); lighting(ax, 'gouraud');
    
    [v_m, f_m, c_m] = createMan();
    [v_w, f_w, c_w] = createWoman();
    [v_h, f_h, c_h] = createHeart();
    
    tf_man = hgtransform('Parent', ax);
    tf_woman = hgtransform('Parent', ax);
    tf_heart = hgtransform('Parent', ax);
    
    patch('Parent', tf_man, 'Faces', f_m, 'Vertices', v_m, 'FaceVertexCData', c_m, 'FaceColor', 'flat', 'EdgeColor', 'none');
    patch('Parent', tf_woman, 'Faces', f_w, 'Vertices', v_w, 'FaceVertexCData', c_w, 'FaceColor', 'flat', 'EdgeColor', 'none');
    patch('Parent', tf_heart, 'Faces', f_h, 'Vertices', v_h, 'FaceVertexCData', c_h, 'FaceColor', 'flat', 'EdgeColor', 'none', 'AmbientStrength', 0.4, 'SpecularStrength', 0.8);
          
    theta1 = deg2rad(90);
    theta2 = deg2rad(-90);
    T_trans_man = makehgtform('translate', [-1.6, 0, 0]);
    T_trans_woman = makehgtform('translate', [1.6, 0, 0]);
    
    omega_heart = 0.4;
    spin_speed = 0.05; 
    
    for frame = 1:500
        if ~isvalid(fig), break; end
        
        s_t = 0.5 + 0.1 * sin(frame * omega_heart)^6; 
        tf_heart.Matrix = makehgtform('scale', s_t);
        
        ang_m = theta1 + frame * spin_speed;
        ang_w = theta2 - frame * spin_speed;
        
        q_m = quaternion([cos(ang_m/2), sin(ang_m/2)*orientation_axis]);
        q_w = quaternion([cos(ang_w/2), sin(ang_w/2)*orientation_axis]);
        
        R_m = eye(4); R_m(1:3, 1:3) = rotmat(q_m, 'frame');
        R_w = eye(4); R_w(1:3, 1:3) = rotmat(q_w, 'frame');
        
        tf_man.Matrix = T_trans_man * R_m;
        tf_woman.Matrix = T_trans_woman * R_w;
        
        drawnow;
        pause(delay_time);
    end
end

function [v, f, c] = createMan()
    skin = [0.89, 0.67, 0.41]; head_skin = [0.95, 0.55, 0.40]; 
    [v, f, c] = initMesh();
    [v, f, c] = addSphere(v, f, c, 0.6, [0, 0, 1.5], head_skin);
    [v, f, c] = addCylinder(v, f, c, 0.5, 1.5, [0, 0, -0.5], skin);
    [v, f, c] = addCylinder(v, f, c, 0.15, 1.2, [-0.8, 0, -0.2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.15, 1.2, [0.8, 0, -0.2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.2, 1.5, [-0.3, 0, -2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.2, 1.5, [0.3, 0, -2], skin);
    
    % Interchangeable Hat Logic
    % [v, f, c] = addCowboyHat(v, f, c, [0, 0, 2.0]); 
    straw_color = [0.85, 0.75, 0.45];
    [v, f, c] = addChineseHat(v, f, c, 1.1, 0.45, [0, 0, 1.95], straw_color);
end

function [v, f, c] = addChineseHat(v, f, c, radius, height, center, color)
    [xc, yc, zc] = cylinder([1, 0], 20);
    [fc, vc] = surf2patch(xc, yc, zc);
    vc(:,1) = vc(:,1) * radius; 
    vc(:,2) = vc(:,2) * radius; 
    vc(:,3) = vc(:,3) * height;
    [v, f, c] = mergeMesh(v, f, c, vc, fc, color, center, 1);
end

function [v, f, c] = addCowboyHat(v, f, c, center)
    brown = [0.4, 0.2, 0.05];
    [v, f, c] = addCylinder(v, f, c, 1.0, 0.05, center, brown);
    [v, f, c] = addCylinder(v, f, c, 0.5, 0.6, center + [0, 0, 0.05], brown);
end

function [v, f, c] = createWoman()
    skin = [0.89, 0.67, 0.41]; head_skin = [0.95, 0.55, 0.40]; 
    blonde_hair = [0.9, 0.8, 0.4]; pink_skirt = [1.0, 0.6, 0.7];
    [v, f, c] = initMesh();
    [v, f, c] = addSphere(v, f, c, 0.55, [0, 0, 1.5], head_skin);
    [v, f, c] = addSphere(v, f, c, [0.15, 0.15, 0.6], [-0.6, 0, 1.2], blonde_hair);
    [v, f, c] = addSphere(v, f, c, [0.15, 0.15, 0.6], [0.6, 0, 1.2], blonde_hair);
    [v, f, c] = addCylinder(v, f, c, 0.4, 1.0, [0, 0, 0.0], skin);
    
    [xc, yc, zc] = cylinder([0.8, 0.4], 15);
    [f_skirt, v_skirt] = surf2patch(xc, yc, zc);
    [v, f, c] = mergeMesh(v, f, c, v_skirt, f_skirt, pink_skirt, [0, 0, -0.5], 1.0);
    
    [v, f, c] = addCylinder(v, f, c, 0.12, 1.2, [-0.7, 0, -0.2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.12, 1.2, [0.7, 0, -0.2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.15, 1.5, [-0.25, 0, -2], skin);
    [v, f, c] = addCylinder(v, f, c, 0.15, 1.5, [0.25, 0, -2], skin);
end

function [v, f, c] = createHeart()
    [X, Y, Z] = meshgrid(linspace(-3, 3, 50));
    V = (X.^2 + (9/4).*Y.^2 + Z.^2 - 1).^3 - X.^2.*Z.^3 - (9/80).*Y.^2.*Z.^3;
    [f, v] = isosurface(X, Y, Z, V, 0);
    c = repmat([1, 0, 0], size(v, 1), 1);
end

function [v, f, c] = initMesh()
    v = []; f = []; c = [];
end

function [v, f, c] = addSphere(v, f, c, scale, center, color)
    [xs, ys, zs] = sphere(12);
    [fs, vs] = surf2patch(xs, ys, zs);
    [v, f, c] = mergeMesh(v, f, c, vs, fs, color, center, scale);
end

function [v, f, c] = addCylinder(v, f, c, radius, height, center, color)
    [xc, yc, zc] = cylinder(1, 12);
    [fc, vc] = surf2patch(xc, yc, zc);
    vc(:,1) = vc(:,1) * radius; vc(:,2) = vc(:,2) * radius; vc(:,3) = vc(:,3) * height;
    [v, f, c] = mergeMesh(v, f, c, vc, fc, color, center, 1);
end

function [v_out, f_out, c_out] = mergeMesh(v, f, c, v_new, f_new, color, translation, scale)
    if isscalar(scale), scale = [scale, scale, scale]; end
    v_new = v_new .* scale;
    v_new = v_new + translation;
    f_new = f_new + size(v, 1);
    c_new = repmat(color, size(v_new, 1), 1);
    v_out = [v; v_new]; f_out = [f; f_new]; c_out = [c; c_new];
end