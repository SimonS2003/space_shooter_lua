-----------------------------------------------------------------------------------------
--
-- level1.lua
--
-----------------------------------------------------------------------------------------

local composer = require("composer")
local scene = composer.newScene()

function scene:create(event)

    local sceneGroup = self.view

    local bullets = {}
    local enemies = {}

    local score = 0
    local lives = 3
    local canShoot = true
    local gameOver = false

    -------------------------------------------------------------------------
    -- Fundo
    -------------------------------------------------------------------------

    local background = display.newRect(
        display.contentCenterX,
        display.contentCenterY,
        display.actualContentWidth,
        display.actualContentHeight
    )

    background:setFillColor(0, 0, 0)
    sceneGroup:insert(background)

    -------------------------------------------------------------------------
    -- Texto de abates
    -------------------------------------------------------------------------

    local scoreText = display.newText({
        text = "Abates: 0",
        x = 90,
        y = 30,
        font = native.systemFontBold,
        fontSize = 22
    })

    sceneGroup:insert(scoreText)

    -------------------------------------------------------------------------
    -- Texto de vidas
    -------------------------------------------------------------------------

    local livesText = display.newText({
        text = "Vidas: 3",
        x = display.contentWidth - 80,
        y = 30,
        font = native.systemFontBold,
        fontSize = 22
    })

    sceneGroup:insert(livesText)

    -------------------------------------------------------------------------
    -- Nave
    -------------------------------------------------------------------------

    local player = display.newImageRect("ship.png", 60, 60)
		player.x = display.contentCenterX
		player.y = display.contentHeight - 80

			player:setFillColor(0, 1, 0)
			sceneGroup:insert(player)

    -------------------------------------------------------------------------
    -- Movimento
    -------------------------------------------------------------------------

    local function movePlayer(event)

        if gameOver then
            return
        end

        player.x = event.x

        if player.x < 25 then
            player.x = 25
        end

        if player.x > display.contentWidth - 25 then
            player.x = display.contentWidth - 25
        end
    end

    Runtime:addEventListener("mouse", movePlayer)

    -------------------------------------------------------------------------
    -- Tiro
    -------------------------------------------------------------------------

    local function shoot(event)

        if gameOver then
            return
        end

        if event.isPrimaryButtonDown and canShoot then

            canShoot = false

            local bullet = display.newRect(
                player.x,
                player.y - 20,
                4,
                5
            )

            bullet:setFillColor(1, 0, 0)

            sceneGroup:insert(bullet)
            table.insert(bullets, bullet)

            transition.to(
                bullet,
                {
                    y = -20,
                    time = 500,
                    onComplete = function()

                        for i = #bullets, 1, -1 do
                            if bullets[i] == bullet then
                                table.remove(bullets, i)
                                break
                            end
                        end

                        display.remove(bullet)
                    end
                }
            )

            timer.performWithDelay(
                2000,
                function()
                    canShoot = true
                end
            )
        end
    end

    Runtime:addEventListener("mouse", shoot)

    -------------------------------------------------------------------------
    -- Spawn de inimigos
    -------------------------------------------------------------------------

    local function spawnEnemy()

        if gameOver then
            return
        end

        local enemy = display.newImageRect("ship.png", 60, 60)

			enemy.x = math.random(30, display.contentWidth - 30)
			enemy.y = -30

			-- vira a nave de cabeça pra baixo
			enemy.rotation = 180

        enemy:setFillColor(1, 0, 1)

        sceneGroup:insert(enemy)
        table.insert(enemies, enemy)

        transition.to(
            enemy,
            {
                y = display.contentHeight + 60,
                time = 10000
            }
        )
    end

    timer.performWithDelay(
        10000,
        spawnEnemy,
        0
    )

    -------------------------------------------------------------------------
    -- Verifica inimigos que escaparam
    -------------------------------------------------------------------------

    local function checkEscapedEnemies()

        if gameOver then
            return
        end

        for i = #enemies, 1, -1 do

            local enemy = enemies[i]

            if enemy and enemy.y > display.contentHeight + 40 then

                display.remove(enemy)
                table.remove(enemies, i)

                lives = lives - 1
                livesText.text = "Vidas: " .. lives

                if lives <= 0 then

                    gameOver = true

                    local gameOverText = display.newText({
                        text = "GAME OVER",
                        x = display.contentCenterX,
                        y = display.contentCenterY,
                        font = native.systemFontBold,
                        fontSize = 42
                    })

                    sceneGroup:insert(gameOverText)
                end
            end
        end
    end

    -------------------------------------------------------------------------
    -- Colisões
    -------------------------------------------------------------------------

    local function checkCollisions()

        if gameOver then
            return
        end

        for i = #bullets, 1, -1 do

            local bullet = bullets[i]

            if bullet then

                for j = #enemies, 1, -1 do

                    local enemy = enemies[j]

                    if enemy then

                        local dx = bullet.x - enemy.x
                        local dy = bullet.y - enemy.y

                        local distance = math.sqrt(
                            dx * dx + dy * dy
                        )

                        if distance < 25 then

                            display.remove(bullet)
                            display.remove(enemy)

                            table.remove(bullets, i)
                            table.remove(enemies, j)

                            score = score + 1
                            scoreText.text =
                                "Abates: " .. score

                            break
                        end
                    end
                end
            end
        end
    end

    Runtime:addEventListener(
        "enterFrame",
        checkCollisions
    )

    Runtime:addEventListener(
        "enterFrame",
        checkEscapedEnemies
    )

end

function scene:show(event)
end

function scene:hide(event)
end

function scene:destroy(event)
end

scene:addEventListener("create", scene)
scene:addEventListener("show", scene)
scene:addEventListener("hide", scene)
scene:addEventListener("destroy", scene)

return scene