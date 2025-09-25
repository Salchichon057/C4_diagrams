workspace {

  model {
    // ======= PERSONAS/ACTORES =======
    farmer = person "Agricultor" "Usuario principal que gestiona fincas y cultivos remotamente."
    fieldOperator = person "Operador de Campo" "Personal que trabaja físicamente en la finca con las máquinas."
    maintenanceTeam = person "Equipo de Mantenimiento" "Técnicos que realizan mantenimiento predictivo de máquinas."
    farmManager = person "Gerente Agrícola" "Supervisa múltiples fincas y toma decisiones estratégicas."

    // ======= SISTEMAS EXTERNOS =======
    azureAD = softwareSystem "Azure Active Directory" "Servicio de autenticación y autorización de Microsoft." {
      tags "AUTENTICACIÓN"
    }
    
    azureIoTHub = softwareSystem "Azure IoT Hub" "Hub para conectividad y gestión de dispositivos IoT de Microsoft." {
      tags "ESB"
    }
    
    azureStorage = softwareSystem "Azure Storage" "Servicio de almacenamiento cloud de Microsoft para archivos y datos históricos." {
      tags "ALMACENAMIENTO"
    }

    iotDevices = softwareSystem "IoT Devices Network" "Red de sensores y dispositivos IoT distribuidos en las fincas." {
      soilSensors = container "Soil Sensors" "IoT Hardware" "Sensores de humedad, pH y nutrientes del suelo." {
        tags "Servicio de IA"
      }
      climateSensors = container "Climate Sensors" "IoT Hardware" "Sensores de temperatura, humedad ambiental y luz." {
        tags "Servicio de IA"
      }
      machineSensors = container "Machine Sensors" "IoT Hardware" "Sensores en tractores, cosechadoras y equipamiento agrícola." {
        tags "Servicio de IA"
      }
      edgeGateway = container "Edge Gateway" "C++ Application" "Gateway que procesa datos IoT antes de enviar al cloud." {
        tags "ESB"
      }
    }

    // ======= SISTEMA PRINCIPAL - SMART FARMING PLATFORM =======
    smartFarmingPlatform = softwareSystem "Smart Farming Platform (SFS)" "Plataforma centralizada para agricultura inteligente con IoT y Digital Twins." {
      // Frontend Applications (según enunciado)
      webApp = container "Web Application" "Angular SPA" "Aplicación web para gestión de fincas y monitoreo - incluye analytics y reportes." {
        tags "WEB"
      }
      mobileApp = container "Mobile App" "Flutter Application" "App móvil para agricultores en campo." {
        tags "WEB"
      }

      // API Layer
      apiGateway = container "API Gateway" "Ocelot/.NET Gateway" "Punto de entrada unificado para todas las APIs." {
        tags "API Gateway"
      }

      // Core Microservices (según enunciado)
      digitalTwinService = container "Digital Twin Service" ".NET Core Microservice" "Creación y gestión de réplicas digitales de fincas y máquinas." {
        tags "Servicio de IA"
      }
      iotDataService = container "IoT Data Service" ".NET Core Microservice" "Procesamiento y recolección de datos de sensores IoT en tiempo real." {
        tags "API Gateway"
      }
      predictiveMaintenanceService = container "Predictive Maintenance Service" ".NET Core Microservice" "Análisis predictivo para mantenimiento de máquinas agrícolas." {
        tags "Servicio de IA"
      }
      resourceOptimizationService = container "Resource Optimization Service" ".NET Core Microservice" "Optimización de agua, fertilizantes y energía." {
        tags "Servicio de IA"
      }

      // Data and AI Services (según enunciado)
      simulationEngine = container "Simulation Engine" "Python/ML Service" "Motor de simulaciones dinámicas para predicciones agrícolas." {
        tags "Servicio de IA"
      }

      // Data Storage - CQRS Pattern (según enunciado)
      writeDatabase = container "Write Database" "SQL Server" "Base de datos de escritura para comandos (fincas, cultivos, IoT data, digital twins)." {
        tags "BD"
      }
      readDatabase = container "Read Database" "SQL Server" "Base de datos de lectura optimizada para consultas y reportes." {
        tags "BD"
      }
    }

    // ======= RELACIONES SISTEMA A SISTEMA =======
    farmer -> smartFarmingPlatform "Gestiona fincas y monitorea cultivos" "HTTPS"
    fieldOperator -> smartFarmingPlatform "Consulta datos de campo en tiempo real" "HTTPS"
    maintenanceTeam -> smartFarmingPlatform "Recibe alertas de mantenimiento" "HTTPS"
    farmManager -> smartFarmingPlatform "Analiza rendimiento y toma decisiones" "HTTPS"

    // ======= RELACIONES DIRECTAS USUARIO-CONTENEDOR =======
    // Web Application
    farmer -> webApp "Accede a la interfaz web para gestión de fincas" "HTTPS"
    // ======= RELACIONES DIRECTAS USUARIO-CONTENEDOR =======
    // Web Application (incluye analytics integrados)
    farmer -> webApp "Accede a la interfaz web para gestión de fincas y analytics" "HTTPS"
    farmManager -> webApp "Usa panel web para supervisión ejecutiva y reportes" "HTTPS"
    maintenanceTeam -> webApp "Monitorea estado de equipos desde web" "HTTPS"
    
    // Mobile Application  
    farmer -> mobileApp "Usa app móvil para monitoreo en campo" "HTTPS"
    fieldOperator -> mobileApp "Consulta datos en tiempo real desde campo" "HTTPS"

    smartFarmingPlatform -> iotDevices "Recibe datos de sensores" "MQTT/HTTPS"
    smartFarmingPlatform -> azureAD "Autenticación de usuarios" "OAuth2"
    smartFarmingPlatform -> azureIoTHub "Conectividad IoT" "MQTT/HTTPS"
    smartFarmingPlatform -> azureStorage "Almacenamiento de datos" "HTTPS"

    // ======= RELACIONES SIMPLIFICADAS CONTENEDOR A CONTENEDOR =======
    
    // Frontend to API Gateway
    webApp -> apiGateway "Consume APIs" "HTTPS"
    mobileApp -> apiGateway "Consume APIs" "HTTPS"

    // API Gateway to Core Microservices
    apiGateway -> digitalTwinService "Enruta solicitudes de Digital Twins" "HTTP"
    apiGateway -> iotDataService "Enruta datos IoT" "HTTP"
    apiGateway -> predictiveMaintenanceService "Enruta solicitudes de mantenimiento" "HTTP"
    apiGateway -> resourceOptimizationService "Enruta optimizaciones" "HTTP"

    // Authentication
    apiGateway -> azureAD "Valida tokens de autenticación" "OAuth2"
    webApp -> azureAD "Autenticación SSO" "OAuth2"
    mobileApp -> azureAD "Autenticación móvil" "OAuth2"

    // CQRS Pattern - Write Operations (Commands)
    digitalTwinService -> writeDatabase "Escribe modelos y estados de Digital Twins" "SQL"
    iotDataService -> writeDatabase "Escribe datos IoT en tiempo real" "SQL"
    predictiveMaintenanceService -> writeDatabase "Escribe análisis de mantenimiento" "SQL"
    resourceOptimizationService -> writeDatabase "Escribe recomendaciones de optimización" "SQL"

    // CQRS Pattern - Read Operations (Queries)  
    digitalTwinService -> readDatabase "Consulta modelos para análisis" "SQL"
    iotDataService -> readDatabase "Consulta históricos IoT para reportes" "SQL"
    predictiveMaintenanceService -> readDatabase "Consulta históricos para predicciones" "SQL"
    resourceOptimizationService -> readDatabase "Consulta datos para optimización" "SQL"
    webApp -> readDatabase "Consulta datos para interfaces y reportes" "SQL"

    // AI/ML Services Integration
    digitalTwinService -> simulationEngine "Solicita simulaciones" "HTTP"
    predictiveMaintenanceService -> simulationEngine "Utiliza modelos ML para predicciones" "HTTP"
    resourceOptimizationService -> simulationEngine "Utiliza algoritmos de optimización" "HTTP"
    simulationEngine -> readDatabase "Lee datos para simulación" "SQL"

    // External Integrations
    iotDataService -> azureIoTHub "Recibe datos de dispositivos" "MQTT"
    digitalTwinService -> azureIoTHub "Consulta estado de dispositivos IoT" "HTTPS"
    predictiveMaintenanceService -> azureIoTHub "Monitorea salud de máquinas" "HTTPS"
    digitalTwinService -> azureStorage "Almacena modelos de Digital Twins" "HTTPS"
    
    // Direct IoT Device connections
    iotDataService -> soilSensors "Recibe datos de sensores de suelo" "MQTT"
    iotDataService -> climateSensors "Recibe datos climáticos" "MQTT"
    iotDataService -> machineSensors "Recibe datos de máquinas" "MQTT"

    // IoT Device Network Internal
    soilSensors -> edgeGateway "Envía datos de suelo" "LoRa/WiFi"
    climateSensors -> edgeGateway "Envía datos climáticos" "LoRa/WiFi" 
    machineSensors -> edgeGateway "Envía datos de máquinas" "CAN Bus/WiFi"
    edgeGateway -> azureIoTHub "Envía datos procesados" "MQTT"

    // User to External System Direct Access
    maintenanceTeam -> azureIoTHub "Monitorea dispositivos IoT directamente" "HTTPS"
    farmManager -> azureStorage "Accede reportes históricos directamente" "HTTPS"
    farmer -> azureAD "Autenticación para acceso a la plataforma" "OAuth2"
    fieldOperator -> azureAD "Autenticación para acceso móvil" "OAuth2"
    maintenanceTeam -> azureAD "Autenticación para herramientas técnicas" "OAuth2"
    farmManager -> azureAD "Autenticación para dashboards gerenciales" "OAuth2"
  }

  views {
    theme default

    // ======= C1 - SYSTEM CONTEXT =======
    systemContext smartFarmingPlatform "SystemContext" "Vista de contexto de la plataforma Smart Farming Solutions" {
      include smartFarmingPlatform
      include farmer fieldOperator maintenanceTeam farmManager
      include azureAD azureIoTHub azureStorage iotDevices
      title "C1 - Contexto: Smart Farming Solutions Platform"
      description "Actores principales y sistemas externos que interactúan con la plataforma de agricultura inteligente."
    }

    // ======= C2 - CONTAINER VIEW - SMART FARMING PLATFORM =======
    container smartFarmingPlatform "ContainerView" "Vista de contenedores de la plataforma Smart Farming" {
      include *
      title "C2 - Contenedores: Smart Farming Platform"
      description "Arquitectura interna de microservicios, APIs, bases de datos y componentes de la plataforma, junto con sus relaciones con sistemas externos."
    }

    // ======= ESTILOS PERSONALIZADOS =======
    styles {
      element "WEB" {
        shape webbrowser
        background #FFA500
        color #000000
      }
      element "API Gateway" {
        shape hexagon
        background #FFD700
        color #000000
      }
      element "AUTENTICACIÓN" {
        shape cylinder
        background #8A2BE2
        color #ffffff
      }
      element "ESB" {
        shape cylinder
        background #02944B
        color #ffffff
      }
      element "Servicio de IA" {
        shape roundedbox
        background #87CEEB
        color #000000
      }
      element "BD" {
        shape cylinder
        background #FF6347
        color #ffffff
      }
      element "ALMACENAMIENTO" {
        shape cylinder
        background #87CEFA
        color #000000
      }
      element "CACHE" {
        shape cylinder
        background #FFDB58
        color #000000
      }
      element "CDN" {
        shape roundedbox
        background #00CED1
        color #000000
      }
      
      // Estilos base para elementos no categorizados
      element "Person" {
        shape Person
        background #08427b
        color #ffffff
      }
      element "Software System" {
        background #1168bd
        color #ffffff
      }
      element "Container" {
        background #438dd5
        color #ffffff
      }
    }
  }

  properties {
    "workspace.author" "Smart Farming Solutions Architecture"
    "workspace.description" "Arquitectura C4 para plataforma de agricultura inteligente con IoT y Digital Twins"
  }
}